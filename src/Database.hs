-- This needs to be overhauled
module Database (
    initialiseDB,
    createTables,

) where

{-# LANGUAGE OverloadedStrings #-}

-- See more Database.SQLite.Simple examples at
-- https://hackage.haskell.org/package/sqlite-simple-0.4.18.0/docs/Database-SQLite-Simple.html

import Types
import Database.SQLite.Simple
import Database.SQLite.Simple.Internal
import Control.Applicative
import Database.SQLite.Simple.FromRow
import Database.SQLite.Simple.ToRow

instance FromRow Record where
    fromRow = Record <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

instance FromRow Entry where
    fromRow = Entry <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

instance FromRow Location where
    fromRow = Location <$> field <*> field <*> field

instance ToRow Location where
    toRow (Location latitude street_id_ longitude)
        = toRow (latitude, street_id_, longitude)

instance FromRow Street where
    fromRow = Street <$> field <*> field

instance ToRow Street where
    toRow (Street street_id street_name_)
        = toRow (street_id, street_name_)


initialiseDB :: IO Connection
initialiseDB = open "newhamCrime.sqlite"

createTables :: Connection -> IO ()
createTables conn = do
    -- make 4 tables
        execute_ conn "CREATE TABLE IF NOT EXISTS locations (\
            \location_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,\
            \latitude FLOAT NOT NULL,\
            \street_id NOT NULL,\
            \longitude FLOAT NOT NULL\
            \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS streets (\
            \street_id INTEGER PRIMARY KEY NOT NULL, \
            \street_name VARCHAR(80) NOT NULL\
            \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS outcomes (\
            \outcome_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, \
            \outcome_category VARCHAR(80) NOT NULL, \
            \date VARCHAR(80) NOT NULL\
            \)"
        execute_ conn "CREATE TABLE IF NOT EXISTS street_level_crimes (\
            \category VARCHAR(80) NOT NULL,\
            \location_type VARCHAR(80) NOT NULL,\
            \location_id INTEGER NOT NULL,\
            \context VARCHAR(80) NOT NULL,\
            \outcome_id VARCHAR(80),\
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
    results <- queryNamed conn selectQuery ["latitude" := latitude, "street_id" := street_id, "longitude" := longitude]
    if length results > 0 then
        return . head $ results
    else do 
        let insertQuery = "INSERT INTO locations (latitude, street_id, longitude) VALUES (?, ?, ?)"
        execute conn insertQuery (latitude, street_id, longitude)
        getOrCreateLocation conn latitude street_id longitude

-- needs completing
createRecord :: Connection -> Record -> IO ()
create Record conn record = do
    street <- 
    location <- 
    let entry = Entry {
        category_ = category record,
        location_type_ = location_type record,
        location_street_id_ =,
        context_ = context record,
        outcome_status_category_ =,
        persistent_id_ = persistent_id record,
        api_id_ = id record,
        location_subtype_ =,
        month_ = month record
    }
    execute conn "INSERT INTO street_level_crimes VALUES ()" entry

saveRecords :: Connection -> [Record] -> IO ()
saveRecords conn = mapM_ (createRecord conn)

--add queries here

