USE ArtHistoryExplorer;

CREATE TABLE IF NOT EXISTS ExhibitionStatusLog (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    ExhibitionID INT NOT NULL,
    OldStatus VARCHAR(20),
    NewStatus VARCHAR(20),
    ChangedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

CREATE FUNCTION fn_artwork_age(p_artwork_id INT, p_ref_year INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_year SMALLINT DEFAULT NULL;
    DECLARE v_ref INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_year = NULL;

    IF p_artwork_id IS NULL THEN
        RETURN NULL;
    END IF;

    SET v_ref = IFNULL(p_ref_year, YEAR(CURDATE()));

    SELECT COALESCE(CreationEndYear, CreationStartYear)
      INTO v_year
      FROM Artwork
     WHERE ArtworkID = p_artwork_id;

    IF v_year IS NULL OR v_year > v_ref THEN
        RETURN NULL;
    END IF;

    RETURN v_ref - v_year;
END$$

CREATE FUNCTION fn_exhibition_status(
    p_start DATE,
    p_end DATE,
    p_current VARCHAR(20),
    p_as_of DATE
)
RETURNS VARCHAR(20)
NO SQL
BEGIN
    DECLARE v_date DATE;

    IF p_current = 'Cancelled' THEN
        RETURN 'Cancelled';
    END IF;

    IF p_start IS NULL OR p_end IS NULL THEN
        RETURN p_current;
    END IF;

    IF p_end < p_start THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid exhibition dates: EndDate is earlier than StartDate';
    END IF;

    SET v_date = IFNULL(p_as_of, CURDATE());

    IF v_date < p_start THEN
        RETURN 'Planned';
    ELSEIF v_date > p_end THEN
        RETURN 'Completed';
    END IF;

    RETURN 'Active';
END$$

CREATE PROCEDURE sp_cursor_artist_portfolio_report(OUT p_artists_processed INT)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(255);
    DECLARE v_works INT;
    DECLARE v_first SMALLINT;
    DECLARE v_label VARCHAR(30);
    DECLARE v_msg TEXT;

    DECLARE cur_artist CURSOR FOR
        SELECT ArtistID, CONCAT_WS(' ', FirstName, MiddleName, LastName)
        FROM Artist
        ORDER BY ArtistID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        SET p_artists_processed = -1;
        SELECT CONCAT('Report failed: ', v_msg) AS ErrorMessage;
    END;

    SET p_artists_processed = 0;

    DROP TEMPORARY TABLE IF EXISTS tmp_artist_report;
    CREATE TEMPORARY TABLE tmp_artist_report (
        ArtistID INT,
        ArtistName VARCHAR(255),
        ArtworkCount INT,
        EarliestWork SMALLINT,
        PortfolioLevel VARCHAR(30)
    );

    OPEN cur_artist;
    read_loop: LOOP
        FETCH cur_artist INTO v_id, v_name;

        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(DISTINCT aa.ArtworkID), MIN(aw.CreationStartYear)
          INTO v_works, v_first
          FROM ArtworkArtist aa
          JOIN Artwork aw ON aw.ArtworkID = aa.ArtworkID
         WHERE aa.ArtistID = v_id;

        IF v_works = 0 THEN
            SET v_label = 'No recorded artworks';
        ELSEIF v_works = 1 THEN
            SET v_label = 'Single work recorded';
        ELSE
            SET v_label = 'Multiple works recorded';
        END IF;

        INSERT INTO tmp_artist_report
        VALUES (v_id, v_name, v_works, v_first, v_label);

        SET p_artists_processed = p_artists_processed + 1;
    END LOOP;

    CLOSE cur_artist;

    SELECT * FROM tmp_artist_report ORDER BY ArtistID;
    DROP TEMPORARY TABLE tmp_artist_report;
END$$

CREATE PROCEDURE sp_cursor_refresh_exhibition_status(
    IN p_as_of DATE,
    OUT p_updated INT,
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_start DATE;
    DECLARE v_end DATE;
    DECLARE v_current VARCHAR(20);
    DECLARE v_new VARCHAR(20);
    DECLARE v_msg TEXT;
    DECLARE v_err INT;

    DECLARE cur_exh CURSOR FOR
        SELECT ExhibitionID, StartDate, EndDate, ExhibitionStatus
        FROM Exhibition
        WHERE ExhibitionStatus <> 'Cancelled'
        ORDER BY ExhibitionID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_updated = 0;
        SET p_status = CONCAT('FAILED (error ', v_err, '): ',
                              LEFT(v_msg, 150), ' - all changes rolled back');
    END;

    SET p_updated = 0;
    START TRANSACTION;

    OPEN cur_exh;
    exh_loop: LOOP
        FETCH cur_exh INTO v_id, v_start, v_end, v_current;

        IF done = 1 THEN
            LEAVE exh_loop;
        END IF;

        SET v_new = fn_exhibition_status(v_start, v_end, v_current, p_as_of);

        IF v_new <> v_current THEN
            UPDATE Exhibition
               SET ExhibitionStatus = v_new
             WHERE ExhibitionID = v_id;

            IF v_new = 'Completed' THEN
                UPDATE ArtworkDisplay
                   SET DisplayStatus = 'Removed'
                 WHERE ExhibitionID = v_id
                   AND DisplayStatus IN ('Planned', 'Displayed');
            ELSEIF v_new = 'Active' THEN
                UPDATE ArtworkDisplay
                   SET DisplayStatus = 'Displayed'
                 WHERE ExhibitionID = v_id
                   AND DisplayStatus = 'Planned';
            END IF;

            SET p_updated = p_updated + 1;
        END IF;
    END LOOP;

    CLOSE cur_exh;
    COMMIT;

    SET p_status = CONCAT('SUCCESS: ', p_updated,
                          ' exhibition(s) updated as of ', p_as_of);
END$$

CREATE PROCEDURE sp_add_artwork(
    IN p_title VARCHAR(200),
    IN p_start_year SMALLINT,
    IN p_end_year SMALLINT,
    IN p_type VARCHAR(50),
    IN p_description TEXT,
    IN p_origin_loc INT,
    IN p_artist_id INT,
    IN p_medium_id INT,
    OUT p_new_id INT,
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE v_id INT;
    DECLARE v_msg TEXT;
    DECLARE v_err INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_new_id = NULL;
        SET p_status = CONCAT('FAILED (error ', v_err, '): ', LEFT(v_msg, 150));
    END;

    IF p_title IS NULL OR TRIM(p_title) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Artwork title is required';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Artist WHERE ArtistID = p_artist_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Artist does not exist';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Medium WHERE MediumID = p_medium_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Medium does not exist';
    END IF;

    START TRANSACTION;

    SELECT IFNULL(MAX(ArtworkID), 0) + 1
      INTO v_id
      FROM Artwork
     FOR UPDATE;

    INSERT INTO Artwork
        (ArtworkID, Title, CreationStartYear, CreationEndYear, ArtworkType,
         ArtworkDescription, AssociationType, OriginLocationID)
    VALUES
        (v_id, TRIM(p_title), p_start_year, p_end_year, p_type,
         p_description, IF(p_origin_loc IS NULL, NULL, 'Place of creation'),
         p_origin_loc);

    INSERT INTO ArtworkArtist (ArtworkID, ArtistID)
    VALUES (v_id, p_artist_id);

    INSERT INTO ArtworkMedium (ArtworkID, MediumID, UsageNote, PrimaryMediumFlag)
    VALUES (v_id, p_medium_id, 'Primary medium', TRUE);

    COMMIT;

    SET p_new_id = v_id;
    SET p_status = CONCAT('SUCCESS: artwork ', v_id,
                          ' created with 1 artist and 1 medium');
END$$

CREATE PROCEDURE sp_cancel_exhibition(
    IN p_exhibition_id INT,
    OUT p_displays_cancelled INT,
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE v_current VARCHAR(20) DEFAULT NULL;
    DECLARE v_msg TEXT;
    DECLARE v_err INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MYSQL_ERRNO, v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_displays_cancelled = 0;
        SET p_status = CONCAT('FAILED (error ', v_err, '): ', LEFT(v_msg, 150));
    END;

    SELECT ExhibitionStatus
      INTO v_current
      FROM Exhibition
     WHERE ExhibitionID = p_exhibition_id;

    IF v_current IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Exhibition does not exist';
    ELSEIF v_current = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A completed exhibition cannot be cancelled';
    ELSEIF v_current = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Exhibition is already cancelled';
    END IF;

    START TRANSACTION;

    UPDATE Exhibition
       SET ExhibitionStatus = 'Cancelled'
     WHERE ExhibitionID = p_exhibition_id;

    UPDATE ArtworkDisplay
       SET DisplayStatus = 'Cancelled',
           DisplayNote = CONCAT_WS('; ', DisplayNote, 'Exhibition cancelled')
     WHERE ExhibitionID = p_exhibition_id
       AND DisplayStatus IN ('Planned', 'Displayed');

    SET p_displays_cancelled = ROW_COUNT();

    COMMIT;

    SET p_status = CONCAT('SUCCESS: exhibition ', p_exhibition_id, ' cancelled');
END$$

CREATE TRIGGER trg_display_before_insert
BEFORE INSERT ON ArtworkDisplay
FOR EACH ROW
BEGIN
    DECLARE v_start DATE;
    DECLARE v_end DATE;
    DECLARE v_status VARCHAR(20);

    SELECT StartDate, EndDate, ExhibitionStatus
      INTO v_start, v_end, v_status
      FROM Exhibition
     WHERE ExhibitionID = NEW.ExhibitionID;

    IF v_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot display an artwork in a cancelled exhibition';
    END IF;

    IF v_status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add artworks to a completed exhibition';
    END IF;

    IF NEW.DisplayStartDate IS NULL THEN
        SET NEW.DisplayStartDate = v_start;
    END IF;

    IF NEW.DisplayEndDate IS NULL THEN
        SET NEW.DisplayEndDate = v_end;
    END IF;

    IF NEW.DisplayStartDate < v_start OR NEW.DisplayEndDate > v_end THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Display dates must fall within the exhibition dates';
    END IF;
END$$

CREATE TRIGGER trg_exhibition_after_update
AFTER UPDATE ON Exhibition
FOR EACH ROW
BEGIN
    IF OLD.ExhibitionStatus = 'Cancelled'
       AND NEW.ExhibitionStatus <> 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A cancelled exhibition cannot be reactivated';
    END IF;

    IF NOT (OLD.ExhibitionStatus <=> NEW.ExhibitionStatus) THEN
        INSERT INTO ExhibitionStatusLog
            (ExhibitionID, OldStatus, NewStatus)
        VALUES
            (NEW.ExhibitionID, OLD.ExhibitionStatus, NEW.ExhibitionStatus);
    END IF;
END$$

DELIMITER ;


CALL sp_cursor_artist_portfolio_report(@artists_processed);
SELECT @artists_processed AS artists_processed;

SELECT fn_artwork_age(1, 2026) AS mona_lisa_age;
SELECT ArtworkID, Title,
       COALESCE(CreationEndYear, CreationStartYear) AS CreationYear,
       fn_artwork_age(ArtworkID, 2026) AS AgeYears
FROM Artwork
ORDER BY ArtworkID;

SELECT ExhibitionID, ExhibitionTitle, ExhibitionStatus AS StoredStatus,
       fn_exhibition_status(StartDate, EndDate, ExhibitionStatus, '2027-03-15') AS StatusOnDate
FROM Exhibition;

SELECT ExhibitionID, ExhibitionTitle, StartDate, EndDate, ExhibitionStatus
FROM Exhibition ORDER BY ExhibitionID;

CALL sp_cursor_refresh_exhibition_status('2027-03-15', @updated, @message);
SELECT @updated AS exhibitions_updated, @message AS result_message;

SELECT ExhibitionID, ExhibitionTitle, ExhibitionStatus
FROM Exhibition ORDER BY ExhibitionID;
SELECT ArtworkID, ExhibitionID, DisplayStatus
FROM ArtworkDisplay ORDER BY ExhibitionID, ArtworkID;

CALL sp_add_artwork(
    'Water Lilies', 1916, 1926, 'Painting',
    'Series of large pond landscapes', NULL, 4, 1, @new_artwork_id, @add_status
);
SELECT @new_artwork_id AS new_artwork_id, @add_status AS status;

SELECT aw.ArtworkID, aw.Title, aa.ArtistID, am.MediumID, am.PrimaryMediumFlag
FROM Artwork aw
JOIN ArtworkArtist aa ON aa.ArtworkID = aw.ArtworkID
JOIN ArtworkMedium am ON am.ArtworkID = aw.ArtworkID
WHERE aw.ArtworkID = @new_artwork_id;

CALL sp_cancel_exhibition(3, @cancelled_displays, @cancel_status);
SELECT @cancelled_displays AS displays_cancelled, @cancel_status AS status;
SELECT ExhibitionID, ExhibitionStatus FROM Exhibition WHERE ExhibitionID = 3;
SELECT ArtworkID, ExhibitionID, DisplayStatus, DisplayNote
FROM ArtworkDisplay WHERE ExhibitionID = 3;

SELECT LogID, ExhibitionID, OldStatus, NewStatus, ChangedAt
FROM ExhibitionStatusLog
ORDER BY LogID;

SHOW TABLES;
SELECT COUNT(*) AS total_artworks FROM Artwork;
SELECT COUNT(*) AS total_artists FROM Artist;
SELECT COUNT(*) AS total_exhibitions FROM Exhibition;
