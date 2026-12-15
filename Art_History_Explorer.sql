DROP DATABASE IF EXISTS ArtHistoryExplorer;
CREATE DATABASE ArtHistoryExplorer;
USE ArtHistoryExplorer;


CREATE TABLE Artist (
    ArtistID INT PRIMARY KEY,
    FirstName VARCHAR(80) NOT NULL,
    MiddleName VARCHAR(80),
    LastName VARCHAR(80),
    BirthYear SMALLINT,
    DeathYear SMALLINT,
    Nationality VARCHAR(60),
    Biography TEXT,
    CONSTRAINT chk_artist_years
        CHECK (BirthYear IS NULL OR DeathYear IS NULL OR DeathYear >= BirthYear)
);

CREATE TABLE Location (
    LocationID INT PRIMARY KEY,
    PlaceName VARCHAR(150),
    City VARCHAR(100),
    Region VARCHAR(100),
    Country VARCHAR(100) NOT NULL,
    Latitude DECIMAL(9,6),
    Longitude DECIMAL(9,6),
    CONSTRAINT chk_lat CHECK (Latitude IS NULL OR Latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_lon CHECK (Longitude IS NULL OR Longitude BETWEEN -180 AND 180)
);

CREATE TABLE ArtPeriod (
    PeriodID INT PRIMARY KEY,
    PeriodName VARCHAR(100) NOT NULL UNIQUE,
    StartYear SMALLINT,
    EndYear SMALLINT,
    Description TEXT,
    CONSTRAINT chk_period_years
        CHECK (StartYear IS NULL OR EndYear IS NULL OR EndYear >= StartYear)
);

CREATE TABLE Medium (
    MediumID INT PRIMARY KEY,
    MediumName VARCHAR(100) NOT NULL UNIQUE,
    MediumCategory VARCHAR(50),
    Description TEXT
);

CREATE TABLE HistoricalContext (
    ContextID INT PRIMARY KEY,
    ContextName VARCHAR(150) NOT NULL,
    StartYear SMALLINT,
    EndYear SMALLINT,
    Description TEXT,
    Region VARCHAR(100),
    CONSTRAINT chk_context_years
        CHECK (StartYear IS NULL OR EndYear IS NULL OR EndYear >= StartYear)
);

CREATE TABLE Movement (
    MovementID INT PRIMARY KEY,
    MovementName VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    StartYear SMALLINT,
    EndYear SMALLINT,
    Characteristics TEXT,
    PeriodID INT NOT NULL,
    CONSTRAINT fk_movement_period FOREIGN KEY (PeriodID) REFERENCES ArtPeriod(PeriodID),
    CONSTRAINT chk_movement_years
        CHECK (StartYear IS NULL OR EndYear IS NULL OR EndYear >= StartYear)
);

CREATE TABLE Museum (
    MuseumID INT PRIMARY KEY,
    MuseumName VARCHAR(150) NOT NULL,
    Website VARCHAR(255),
    FoundedYear SMALLINT,
    Street VARCHAR(200),
    PostalCode VARCHAR(20),
    LocationID INT NOT NULL,
    CONSTRAINT fk_museum_location FOREIGN KEY (LocationID) REFERENCES Location(LocationID)
);

CREATE TABLE Exhibition (
    ExhibitionID INT PRIMARY KEY,
    ExhibitionTitle VARCHAR(200) NOT NULL,
    StartDate DATE,
    EndDate DATE,
    Description TEXT,
    ExhibitionStatus VARCHAR(20) NOT NULL DEFAULT 'Planned',
    MuseumID INT NOT NULL,
    CONSTRAINT fk_exhibition_museum FOREIGN KEY (MuseumID) REFERENCES Museum(MuseumID),
    CONSTRAINT chk_exh_dates
        CHECK (StartDate IS NULL OR EndDate IS NULL OR EndDate >= StartDate),
    CONSTRAINT chk_exh_status
        CHECK (ExhibitionStatus IN ('Planned','Active','Completed','Cancelled'))
);

CREATE TABLE Artwork (
    ArtworkID INT PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    CreationStartYear SMALLINT,
    CreationEndYear SMALLINT,
    ArtworkType VARCHAR(50),
    ArtworkDescription TEXT,
    AssociationType VARCHAR(50),
    OriginLocationID INT,
    CONSTRAINT fk_artwork_location FOREIGN KEY (OriginLocationID) REFERENCES Location(LocationID),
    CONSTRAINT chk_artwork_years
        CHECK (CreationStartYear IS NULL OR CreationEndYear IS NULL
               OR CreationEndYear >= CreationStartYear)
);

CREATE TABLE ArtworkImage (
    ArtworkID INT NOT NULL,
    ImageURL VARCHAR(500) NOT NULL,
    PRIMARY KEY (ArtworkID, ImageURL),
    CONSTRAINT fk_image_artwork FOREIGN KEY (ArtworkID)
        REFERENCES Artwork(ArtworkID) ON DELETE CASCADE
);

CREATE TABLE ArtworkArtist (
    ArtworkID INT NOT NULL,
    ArtistID INT NOT NULL,
    PRIMARY KEY (ArtworkID, ArtistID),
    CONSTRAINT fk_aa_artwork FOREIGN KEY (ArtworkID)
        REFERENCES Artwork(ArtworkID) ON DELETE CASCADE,
    CONSTRAINT fk_aa_artist FOREIGN KEY (ArtistID) REFERENCES Artist(ArtistID)
);

CREATE TABLE ArtworkMovement (
    ArtworkID INT NOT NULL,
    MovementID INT NOT NULL,
    AssociationRole VARCHAR(80),
    ClassificationNote TEXT,
    PRIMARY KEY (ArtworkID, MovementID),
    CONSTRAINT fk_am_artwork FOREIGN KEY (ArtworkID)
        REFERENCES Artwork(ArtworkID) ON DELETE CASCADE,
    CONSTRAINT fk_am_movement FOREIGN KEY (MovementID) REFERENCES Movement(MovementID)
);

CREATE TABLE ArtworkMedium (
    ArtworkID INT NOT NULL,
    MediumID INT NOT NULL,
    UsageNote VARCHAR(255),
    PrimaryMediumFlag BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (ArtworkID, MediumID),
    CONSTRAINT fk_amed_artwork FOREIGN KEY (ArtworkID)
        REFERENCES Artwork(ArtworkID) ON DELETE CASCADE,
    CONSTRAINT fk_amed_medium FOREIGN KEY (MediumID) REFERENCES Medium(MediumID)
);

CREATE TABLE MovementContext (
    MovementID INT NOT NULL,
    ContextID INT NOT NULL,
    InfluenceType VARCHAR(80),
    ContextNote TEXT,
    PRIMARY KEY (MovementID, ContextID),
    CONSTRAINT fk_mc_movement FOREIGN KEY (MovementID) REFERENCES Movement(MovementID),
    CONSTRAINT fk_mc_context FOREIGN KEY (ContextID) REFERENCES HistoricalContext(ContextID)
);

CREATE TABLE ArtworkDisplay (
    ArtworkID INT NOT NULL,
    ExhibitionID INT NOT NULL,
    DisplayStartDate DATE,
    DisplayEndDate DATE,
    GalleryArea VARCHAR(100),
    DisplayStatus VARCHAR(20) NOT NULL DEFAULT 'Planned',
    DisplayNote TEXT,
    PRIMARY KEY (ArtworkID, ExhibitionID),
    CONSTRAINT fk_ad_artwork FOREIGN KEY (ArtworkID)
        REFERENCES Artwork(ArtworkID) ON DELETE CASCADE,
    CONSTRAINT fk_ad_exhibition FOREIGN KEY (ExhibitionID)
        REFERENCES Exhibition(ExhibitionID) ON DELETE CASCADE,
    CONSTRAINT chk_disp_dates
        CHECK (DisplayStartDate IS NULL OR DisplayEndDate IS NULL
               OR DisplayEndDate >= DisplayStartDate),
    CONSTRAINT chk_disp_status
        CHECK (DisplayStatus IN ('Planned','Displayed','Removed','Cancelled'))
);


INSERT INTO ArtPeriod VALUES
(1,'Renaissance',1400,1600,'Revival of classical learning and naturalistic art in Europe'),
(2,'Baroque',1600,1750,'Dramatic and ornate art of the 17th and early 18th centuries'),
(3,'Modern Art',1860,1970,'Art that broke with academic tradition'),
(4,'Contemporary Art',1970,NULL,'Art from the late 20th century to the present');

INSERT INTO Location VALUES
(1,'Rue de Rivoli','Paris','Ile-de-France','France',48.860600,2.337600),
(2,'Fifth Avenue','New York','New York','USA',40.779400,-73.963200),
(3,'West 53rd Street','New York','New York','USA',40.761400,-73.977600),
(4,'Florence','Florence','Tuscany','Italy',43.769600,11.255800),
(5,'Saint-Remy-de-Provence','Saint-Remy-de-Provence','Provence','France',43.789000,4.832000),
(6,'Paris','Paris','Ile-de-France','France',48.856600,2.352200),
(7,'Le Havre','Le Havre','Normandy','France',49.494400,0.107900);

INSERT INTO Artist VALUES
(1,'Leonardo',NULL,'da Vinci',1452,1519,'Italian','Italian painter, inventor and scientist of the High Renaissance'),
(2,'Vincent','Willem','van Gogh',1853,1890,'Dutch','Post-Impressionist painter known for expressive colour'),
(3,'Pablo',NULL,'Picasso',1881,1973,'Spanish','Co-founder of Cubism'),
(4,'Claude','Oscar','Monet',1840,1926,'French','Founder of French Impressionist painting'),
(5,'Salvador',NULL,'Dali',1904,1989,'Spanish','Leading Surrealist painter'),
(6,'Frida',NULL,'Kahlo',1907,1954,'Mexican','Painter known for self-portraits');

INSERT INTO Medium VALUES
(1,'Oil paint','Paint','Pigment bound in drying oil'),
(2,'Poplar panel','Support','Wooden panel used as a painting support'),
(3,'Canvas','Support','Woven fabric used as a painting support'),
(4,'Bronze','Metal','Cast copper alloy used for sculpture');

INSERT INTO Movement VALUES
(1,'High Renaissance','Peak of Italian Renaissance art',1490,1527,'Harmony, balance and idealised naturalism',1),
(2,'Impressionism','Painting of fleeting light and everyday scenes',1865,1886,'Visible brushstrokes and focus on light',3),
(3,'Post-Impressionism','Reaction to Impressionism',1886,1905,'Symbolic content and expressive colour',3),
(4,'Cubism','Fragmented geometric depiction of subjects',1907,1914,'Multiple viewpoints and geometric forms',3),
(5,'Surrealism','Art of dreams and the unconscious',1924,NULL,'Dreamlike imagery and unexpected juxtapositions',3);

INSERT INTO HistoricalContext VALUES
(1,'Italian Renaissance humanism',1350,1550,'Revival of classical learning in Italy','Italy'),
(2,'Industrialisation and urban modernity',1850,1900,'Rapid industrial and urban change in Europe','Europe'),
(3,'Spanish Civil War',1936,1939,'Civil conflict in Spain','Spain'),
(4,'World War I',1914,1918,'Global war that shaped early 20th-century culture','Europe');

INSERT INTO Museum VALUES
(1,'Musee du Louvre','https://www.louvre.fr',1793,'Rue de Rivoli','75001',1),
(2,'The Metropolitan Museum of Art','https://www.metmuseum.org',1870,'1000 Fifth Avenue','10028',2),
(3,'Museum of Modern Art','https://www.moma.org',1929,'11 West 53rd Street','10019',3);

INSERT INTO Exhibition VALUES
(1,'Faces of the Renaissance','2026-01-15','2026-04-30','Sample exhibition on Renaissance portraiture','Completed',1),
(2,'Modern Visions','2026-09-01','2027-01-31','Sample exhibition on modern art movements','Active',3),
(3,'Light and Impression','2027-03-01','2027-06-30','Sample exhibition on Impressionism','Planned',2);

INSERT INTO Artwork VALUES
(1,'Mona Lisa',1503,1519,'Painting','Half-length portrait of a seated woman','Place of creation',4),
(2,'The Starry Night',1889,1889,'Painting','Night sky with swirling clouds over a village','Place of creation',5),
(3,'Guernica',1937,1937,'Painting','Large anti-war painting','Place of creation',6),
(4,'Impression, Sunrise',1872,1872,'Painting','Harbour scene at sunrise','Place of creation',7),
(5,'The Persistence of Memory',1931,1931,'Painting','Melting watches in a dream landscape',NULL,NULL);

INSERT INTO ArtworkImage VALUES
(1,'https://example.org/img/mona_lisa_front.jpg'),
(1,'https://example.org/img/mona_lisa_detail.jpg'),
(2,'https://example.org/img/starry_night.jpg'),
(3,'https://example.org/img/guernica.jpg'),
(4,'https://example.org/img/impression_sunrise.jpg'),
(5,'https://example.org/img/persistence_of_memory.jpg');

INSERT INTO ArtworkArtist VALUES (1,1),(2,2),(3,3),(4,4),(5,5);

INSERT INTO ArtworkMovement VALUES
(1,1,'Primary','Hallmark of High Renaissance portraiture'),
(2,3,'Primary','Expressive colour and symbolic brushwork'),
(3,4,'Primary','Cubist-derived visual language'),
(3,5,'Secondary','Surrealist-influenced imagery noted by some scholars'),
(4,2,'Primary','The title gave Impressionism its name'),
(5,5,'Primary','Iconic Surrealist work');

INSERT INTO ArtworkMedium VALUES
(1,1,'Oil on panel',TRUE),(1,2,'Support: poplar panel',FALSE),
(2,1,'Oil on canvas',TRUE),(2,3,'Support: canvas',FALSE),
(3,1,'Oil on canvas',TRUE),(3,3,'Support: canvas',FALSE),
(4,1,'Oil on canvas',TRUE),(4,3,'Support: canvas',FALSE),
(5,1,'Oil on canvas',TRUE),(5,3,'Support: canvas',FALSE);

INSERT INTO MovementContext VALUES
(1,1,'Intellectual','Humanist ideas shaped Renaissance art'),
(2,2,'Social','Modern city life became a subject of painting'),
(5,4,'Cultural','Post-war disillusionment fed Surrealist ideas');

INSERT INTO ArtworkDisplay VALUES
(1,1,'2026-01-15','2026-04-30','Gallery 1','Removed','Sample display record'),
(2,2,'2026-09-01','2027-01-31','Gallery 5','Displayed','Sample display record'),
(5,2,'2026-09-01','2027-01-31','Gallery 7','Displayed','Surrealism wing'),
(4,3,'2027-03-01','2027-06-30','Gallery 12','Planned','Sample display record');

SHOW TABLES;
SELECT 'ArtPeriod' AS TableName, COUNT(*) AS Rows_ FROM ArtPeriod
UNION ALL SELECT 'Location', COUNT(*) FROM Location
UNION ALL SELECT 'Artist', COUNT(*) FROM Artist
UNION ALL SELECT 'Medium', COUNT(*) FROM Medium
UNION ALL SELECT 'Movement', COUNT(*) FROM Movement
UNION ALL SELECT 'HistoricalContext', COUNT(*) FROM HistoricalContext
UNION ALL SELECT 'Museum', COUNT(*) FROM Museum
UNION ALL SELECT 'Exhibition', COUNT(*) FROM Exhibition
UNION ALL SELECT 'Artwork', COUNT(*) FROM Artwork
UNION ALL SELECT 'ArtworkImage', COUNT(*) FROM ArtworkImage
UNION ALL SELECT 'ArtworkArtist', COUNT(*) FROM ArtworkArtist
UNION ALL SELECT 'ArtworkMovement', COUNT(*) FROM ArtworkMovement
UNION ALL SELECT 'ArtworkMedium', COUNT(*) FROM ArtworkMedium
UNION ALL SELECT 'MovementContext', COUNT(*) FROM MovementContext
UNION ALL SELECT 'ArtworkDisplay', COUNT(*) FROM ArtworkDisplay;


SELECT aw.Title,
       CONCAT_WS(' ', a.FirstName, a.MiddleName, a.LastName) AS Artist,
       m.MovementName, p.PeriodName
FROM Artwork aw
JOIN ArtworkArtist aa ON aw.ArtworkID = aa.ArtworkID
JOIN Artist a ON aa.ArtistID = a.ArtistID
JOIN ArtworkMovement am ON aw.ArtworkID = am.ArtworkID
JOIN Movement m ON am.MovementID = m.MovementID
JOIN ArtPeriod p ON m.PeriodID = p.PeriodID
ORDER BY aw.ArtworkID;

SELECT e.ExhibitionTitle, mu.MuseumName, l.City, aw.Title,
       d.GalleryArea, d.DisplayStatus
FROM ArtworkDisplay d
JOIN Exhibition e ON d.ExhibitionID = e.ExhibitionID
JOIN Museum mu ON e.MuseumID = mu.MuseumID
JOIN Location l ON mu.LocationID = l.LocationID
JOIN Artwork aw ON d.ArtworkID = aw.ArtworkID
ORDER BY e.ExhibitionID;

SELECT aw.Title, l.City AS OriginCity, md.MediumName, am.PrimaryMediumFlag
FROM Artwork aw
LEFT JOIN Location l ON aw.OriginLocationID = l.LocationID
JOIN ArtworkMedium am ON aw.ArtworkID = am.ArtworkID
JOIN Medium md ON am.MediumID = md.MediumID
ORDER BY aw.ArtworkID;

SELECT m.MovementName, h.ContextName, mc.InfluenceType, mc.ContextNote
FROM Movement m
JOIN MovementContext mc ON m.MovementID = mc.MovementID
JOIN HistoricalContext h ON mc.ContextID = h.ContextID;

SELECT a.ArtistID, a.FirstName, a.LastName
FROM Artist a
LEFT JOIN ArtworkArtist aa ON a.ArtistID = aa.ArtistID
WHERE aa.ArtworkID IS NULL;

SELECT m.MovementName, COUNT(am.ArtworkID) AS ArtworkCount
FROM Movement m
LEFT JOIN ArtworkMovement am ON m.MovementID = am.MovementID
GROUP BY m.MovementID, m.MovementName;

CREATE TABLE ExhibitionStatusLog (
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
