{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -Wno-orphans #-}

-- This needs to be overhauled
module Database (
    initialiseDB,
    createTables,
    saveRecords
) where

-- See more Database.SQLite.Simple examples at
-- https://hackage.haskell.org/package/sqlite-simple-0.4.18.0/docs/Database-SQLite-Simple.html

import Types
import Database.SQLite.Simple
import Database.SQLite.Simple.Internal
import Control.Applicative
import Database.SQLite.Simple.FromRow
import Database.SQLite.Simple.ToRow

instance FromRow Record where
    fromRow = Record
        <$> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field

-- instance FromRow OutcomeStatus where
--     fromRow = OutcomeStatus <$> field <*> field <*> field

-- instance ToRow OutcomeStatus where
--     toRow (OutcomeStatus outcome_id outcome date)
--         = toRow (outcome_id, outcome, date)

instance FromRow Street where
    fromRow = Street <$> field <*> field

instance ToRow Street where
    toRow (Street street_id_ street_name_)
        = toRow (street_id_, street_name_)

instance FromRow Location where
    fromRow = Location <$> field <*> field <*> field <*> field

instance ToRow Location where
    toRow (Location location_id latitude street_id longitude) =
        toRow (location_id, latitude, street_id, longitude)

instance FromRow Outcome where
    fromRow = Outcome <$> field <*> field

instance ToRow Outcome where
    toRow (Outcome outcome_category__ date) =
        toRow (outcome_category__, date)

instance FromRow Entry where
    fromRow = Entry
        <$> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field

instance ToRow Entry where
    toRow (Entry category_ location_type_ location_id_ context_ outcome_category_ outcome_date_ persistent_id_ api_id_ location_subtype_ month_)
        = toRow (category_, location_type_, location_id_, context_, outcome_category_, outcome_date_, persistent_id_, api_id_, location_subtype_, month_)


initialiseDB :: IO Connection
initialiseDB = open "newhamCrime.sqlite"

createTables :: Connection -> IO ()
createTables conn = do
    -- make 4 tables
        -- execute_ conn "CREATE TABLE IF NOT EXISTS outcomes (\
        --     \outcome_id INT PRIMARY KEY AUTOINCREMENT NOT NULL, \
        --     \outcome_category VARCHAR(80) NOT NULL, \
        --     \date VARCHAR(80) NOT NULL\
        --     \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS streets (\
            \street_id INTEGER PRIMARY KEY NOT NULL, \
            \street_name VARCHAR(80) NOT NULL\
            \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS locations (\
            \location_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,\
            \latitude VARCHAR(80) NOT NULL,\
            \street_id INTEGER NOT NULL,\
            \longitude VARCHAR(80) NOT NULL\
            \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS street_level_crimes (\
            \category VARCHAR(80) NOT NULL,\
            \location_type VARCHAR(80) NOT NULL,\
            \location_id INTEGER NOT NULL,\
            \context VARCHAR(80) NOT NULL,\
            \outcome_category VARCHAR(80) NOT NULL,\
            \outcome_date VARCHAR(80) NOT NULL,\
            \persistent_id VARCHAR(80) NOT NULL,\
            \api_id VARCHAR(80) PRIMARY KEY NOT NULL,\
            \location_subtype VARCHAR(80) NOT NULL,\
            \month VARCHAR(80) NOT NULL \
            \)"

getOrCreateStreet :: Connection -> Int -> String -> IO Street
getOrCreateStreet conn street_id street_name = do
    let selectQuery = "SELECT * FROM streets WHERE street_id=:street_id AND street_name=:street_name"
    results <- queryNamed conn selectQuery [":street_id" := street_id, ":street_name" := street_name]
    if length results > 0 then
        return . head $ results
    else do
        let insertQuery = "INSERT INTO streets (street_id, street_name) VALUES (?, ?)"
        execute conn insertQuery (street_id, street_name)
        getOrCreateStreet conn street_id street_name

getOrCreateLocation :: Connection -> String -> Int -> String -> IO Location
getOrCreateLocation conn latitude street_id longitude = do
    let selectQuery = "SELECT * FROM locations WHERE latitude=:latitude AND street_id=:street_id AND longitude=:longitude"
    results <- queryNamed conn selectQuery [":latitude" := latitude, ":street_id" := street_id, ":longitude" := longitude]
    if length results > 0 then
        return . head $ results
    else do 
        let insertQuery = "INSERT INTO locations (latitude, street_id, longitude) VALUES (?, ?, ?)"
        execute conn insertQuery (latitude, street_id, longitude)
        getOrCreateLocation conn latitude street_id longitude

-- getOrCreateOutcomeStatus :: Connection -> Maybe String -> Maybe String -> IO OutcomeStatus
-- getOrCreateOutcomeStatus conn outcome date = do
--     let selectQuery = "SELECT * FROM outcomes WHERE outcome=:outcome AND date=:date"
--     results <- queryNamed conn selectQuery ["outcome" := outcome, "date" := date]
--     if length results > 0 then
--         return . head $ results
--     else do
--         let insertQuery = "INSERT INTO outcomes (outcome, date) VALUES (?, ?)"
--         execute conn insertQuery (outcome, date)
--         getOrCreateOutcomeStatus conn outcome date

-- outcome is fucked, need help
createRecord :: Connection -> Record -> IO ()
createRecord conn record = do
    streetEntry <- getOrCreateStreet conn (street_id record) (street_name record)
    locationEntry <- getOrCreateLocation conn (latitude record) (street_id record) (longitude record)
    
    -- outcomeStatusEntry <- case outcome_status record of
    --     Just os -> Just <$> getOrCreateOutcomeStatus conn (outcome os) (date os)
    --     Nothing -> return Nothing

    let entry = Entry {
        category_ = category record,
        location_type_ = location_type record,
        location_id_ = location_id locationEntry,
        context_ = context record,
        -- outcome_status_= outcomeStatusEntry >>= (return . show . outcome_id),
        outcome_category_ = outcome_category record,
        outcome_date_ = outcome_date record,
        persistent_id_ = persistent_id record,
        api_id_ = api_id record,
        location_subtype_ = location_subtype record,
        month_ = month record
    }
    execute conn "INSERT INTO street_level_crimes VALUES (?,?,?,?,?,?,?,?,?,?)" entry

saveRecords :: Connection -> [Record] -> IO ()
saveRecords conn = mapM_ (createRecord conn)

--add queries here