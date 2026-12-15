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

SELECT COUNT(*) AS base_artwork_movement_rows FROM ArtworkMovement;

SELECT COUNT(*) AS joined_artwork_movement_rows
FROM ArtworkMovement am
JOIN Artwork aw ON am.ArtworkID = aw.ArtworkID
JOIN Movement m ON am.MovementID = m.MovementID
JOIN ArtPeriod p ON m.PeriodID = p.PeriodID;

SELECT MovementID
FROM Movement
GROUP BY MovementID
HAVING COUNT(DISTINCT PeriodID) > 1;

SELECT e.ExhibitionID
FROM Exhibition e
JOIN Museum mu ON e.MuseumID = mu.MuseumID
JOIN Location l ON mu.LocationID = l.LocationID
GROUP BY e.ExhibitionID
HAVING COUNT(DISTINCT mu.MuseumID) > 1 OR COUNT(DISTINCT l.City) > 1;
