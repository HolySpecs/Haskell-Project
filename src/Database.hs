{-|
Module          : Database
Description     : Operations relating to databases are located here
Copyright       : (c) Nicholas Henryanto, 2024
                  (c) Chidanand Nagappa Kesti, 2024
Maintainer      : ec20260@qmul.ac.uk
-}

{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-orphans #-}

-- This needs to be overhauled
module Database (
    initialiseDB,
    removeDB,
    createTables,
    saveRecords,
    queryCategoryTotalEntries,
    queryCategoryAllEntries,
    getEntriesData,
    getLocationsData,
    getStreetsData,
    queryCrimesStreetID,
    queryCrimesDate
) where

-- See more Database.SQLite.Simple examples at
-- https://hackage.haskell.org/package/sqlite-simple-0.4.18.0/docs/Database-SQLite-Simple.html

import Types
import Database.SQLite.Simple
import Database.SQLite.Simple.Internal
import Control.Applicative
import Database.SQLite.Simple.FromRow
import Database.SQLite.Simple.ToRow
import System.Directory (doesFileExist, removeFile)

-- | Construct Record Instance from DB row
instance FromRow Record where
    fromRow = Record
        <$> field       -- category
        <*> field       -- location_type
        <*> field       -- latitude
        <*> field       -- street_id
        <*> field       -- street_name
        <*> field       -- longitude
        <*> field       -- context
        <*> field       -- outcome_category
        <*> field       -- outcome_date
        <*> field       -- persistent_id
        <*> field       -- api_id
        <*> field       -- location_subtype
        <*> field       -- month

-- | Construct Street Instance from DB Row
instance FromRow Street where
    fromRow = Street 
        <$> field       -- street_id
        <*> field       -- street_name

-- | Convert Street Instance to streets DB row
instance ToRow Street where
    toRow (Street street_id_ street_name_)
        = toRow (street_id_, street_name_)

-- | Construct Location Instance from DB row
instance FromRow Location where
    fromRow = Location
        <$> field       -- location_id for table
        <*> field       -- latitude
        <*> field       -- street_id
        <*> field       -- longitude

-- | Convert Location Instance to locations DB row
instance ToRow Location where
    toRow (Location location_id latitude street_id longitude) =
        toRow (location_id, latitude, street_id, longitude)

-- | Construct Entry Instance from Db row
instance FromRow Entry where
    fromRow = Entry
        <$> field       -- category
        <*> field       -- location_type
        <*> field       -- location_id obtained from locations db
        <*> field       -- context
        <*> field       -- outcome_category, N/A if outcome doesn't exist
        <*> field       -- outcome_date, N/A if outcome doesn't exist
        <*> field       -- persistent_id
        <*> field       -- api_id
        <*> field       -- location_subtype
        <*> field       -- month

-- | Convert Entry Instance to main table DB row
instance ToRow Entry where
    toRow (Entry category_ location_type_ location_id_ context_ outcome_category_ outcome_date_ persistent_id_ api_id_ location_subtype_ month_)
        = toRow (category_, location_type_, location_id_, context_, outcome_category_, outcome_date_, persistent_id_, api_id_, location_subtype_, month_)

-- | Create the newhamCrime.sqlite file
initialiseDB :: IO Connection
initialiseDB = open "newhamCrime.sqlite"

-- | Delete the newhamCrime.sqlite file if it exists
removeDB :: IO ()
removeDB = do
    let dbPath = "newhamCrime.sqlite"
    fileExists <- doesFileExist dbPath
    if fileExists
        then removeFile dbPath
        else putStrLn "DB does not exist, run create to create DB"

-- | Construct 3 tables
createTables :: Connection -> IO ()
createTables conn = do
        -- | streets table
        execute_ conn "CREATE TABLE IF NOT EXISTS streets (\
            \street_id INTEGER PRIMARY KEY NOT NULL, \
            \street_name VARCHAR(80) NOT NULL\
            \)"
        -- | locations table
        execute_ conn "CREATE TABLE IF NOT EXISTS locations (\
            \location_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,\
            \latitude VARCHAR(80) NOT NULL,\
            \street_id INTEGER NOT NULL,\
            \longitude VARCHAR(80) NOT NULL\
            \)"
        -- | street_level_crimes table
        execute_ conn "CREATE TABLE IF NOT EXISTS street_level_crimes (\
            \category VARCHAR(80) NOT NULL,\
            \location_type VARCHAR(80) NOT NULL,\
            \location_id INTEGER NOT NULL,\
            \context VARCHAR(80) NOT NULL,\
            \outcome_category VARCHAR(80) NOT NULL,\
            \outcome_date VARCHAR(80) NOT NULL,\
            \persistent_id VARCHAR(80) NOT NULL,\
            \api_id INTEGER PRIMARY KEY NOT NULL,\
            \location_subtype VARCHAR(80) NOT NULL,\
            \month VARCHAR(80) NOT NULL \
            \)"

-- | get information about the street from the streets db
getOrCreateStreet :: Connection -> Int -> String -> IO Street
getOrCreateStreet conn street_id street_name = do
    -- | fetch results from the streets db
    let selectQuery = "SELECT * FROM streets WHERE street_id=:street_id AND street_name=:street_name"
    results <- queryNamed conn selectQuery [":street_id" := street_id, ":street_name" := street_name]
    -- | If results do exist return them. If not then add them to the streets database and then return them
    if length results > 0 then
        return . head $ results
    else do
        let insertQuery = "INSERT INTO streets (street_id, street_name) VALUES (?, ?)"
        execute conn insertQuery (street_id, street_name)
        getOrCreateStreet conn street_id street_name

-- | get information about location from the locations db
getOrCreateLocation :: Connection -> String -> Int -> String -> IO Location
getOrCreateLocation conn latitude street_id longitude = do
    -- | fetch results from locations db
    let selectQuery = "SELECT * FROM locations WHERE latitude=:latitude AND street_id=:street_id AND longitude=:longitude"
    results <- queryNamed conn selectQuery [":latitude" := latitude, ":street_id" := street_id, ":longitude" := longitude]
    -- | If results do exist return them. If not then add them to the locations database and return them
    if length results > 0 then
        return . head $ results
    else do 
        let insertQuery = "INSERT INTO locations (latitude, street_id, longitude) VALUES (?, ?, ?)"
        execute conn insertQuery (latitude, street_id, longitude)
        getOrCreateLocation conn latitude street_id longitude

-- | Add to the main database
createRecord :: Connection -> Record -> IO ()
createRecord conn record = do
    -- | Add data to the streets and locations database first
    streetEntry <- getOrCreateStreet conn (street_id record) (street_name record)
    locationEntry <- getOrCreateLocation conn (latitude record) (street_id record) (longitude record)
    -- | Adding information to fill in the steet_level_crimes database
    let entry = Entry {
        category_ = category record,
        location_type_ = location_type record,
        location_id_ = location_id locationEntry,       -- generated from sqlite row
        context_ = context record,
        outcome_category_ = outcome_category record,
        outcome_date_ = outcome_date record,
        persistent_id_ = persistent_id record,
        api_id_ = api_id record,
        location_subtype_ = location_subtype record,
        month_ = month record
    }
    -- | execute insertion of data
    execute conn "INSERT INTO street_level_crimes VALUES (?,?,?,?,?,?,?,?,?,?)" entry

-- | Save database
saveRecords :: Connection -> [Record] -> IO ()
saveRecords conn = mapM_ (createRecord conn)

-- | Get all data from streets table
getStreetsData :: Connection -> IO [Street]
getStreetsData conn = do
    let streetsQuery = "SELECT * FROM streets"
    query_ conn streetsQuery

-- | Get all the data from locations table
getLocationsData :: Connection -> IO [Location]
getLocationsData conn = do
    let locationsQuery = "SELECT * FROM locations"
    query_ conn locationsQuery

-- | Get all the data from street_level_crimes table
getEntriesData :: Connection -> IO [Entry]
getEntriesData conn = do
    let entriesQuery = "SELECT * FROM street_level_crimes"
    query_ conn entriesQuery

-- | Query to list unique crime categories and group them
queryCategoryTotalEntries :: Connection -> IO ()
queryCategoryTotalEntries conn = do
    let categoryQuery = "SELECT category, COUNT(*) FROM street_level_crimes GROUP BY category"
    queryResults <- query_ conn categoryQuery :: IO [(String, Int)]
    mapM_ (\(category, count) -> putStrLn $ "Category: " ++ category ++ ", Count: " ++ show count) queryResults

-- | Query to list crimes given streetID
queryCrimesStreetID :: Connection -> Int -> IO [Entry]
queryCrimesStreetID conn street_id = do
    let dbQuery = "SELECT category, location_type, street_level_crimes.location_id, context, outcome_category, outcome_date, persistent_id, api_id, location_subtype, month \
                \FROM street_level_crimes \
                \INNER JOIN locations ON street_level_crimes.location_id = locations.location_id \
                \INNER JOIN streets ON locations.street_id = streets.street_id \
                \WHERE streets.street_id=?"
    query conn dbQuery [street_id]

-- | Query to return records with given category
queryCategoryAllEntries :: Connection -> String -> IO [Record]
queryCategoryAllEntries conn categoryName = do
    putStrLn $ "Looking for " ++ categoryName ++ " entries..."
    let sql = "SELECT street_level_crimes.category, street_level_crimes.location_type, locations.latitude, locations.street_id, streets.street_name, locations.longitude, street_level_crimes.context, street_level_crimes.outcome_category, street_level_crimes.outcome_date, street_level_crimes.persistent_id, street_level_crimes.api_id, street_level_crimes.location_subtype, street_level_crimes.month \
                \FROM street_level_crimes \
                \INNER JOIN locations ON street_level_crimes.location_id = locations.location_id \
                \INNER JOIN streets ON locations.street_id = streets.street_id \
                \WHERE street_level_crimes.category = ?"
    query conn sql [categoryName]

queryCrimesDate :: Connection -> String ->IO [Entry]
queryCrimesDate conn yearMonth = do
    let sql = "SELECT * FROM street_level_crimes WHERE month=?"
    query conn sql [yearMonth]
