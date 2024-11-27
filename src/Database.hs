-- This needs to be overhauled
module Database where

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
    fromRow = Record <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

instance FromRow Location where
    fromRow = Location <$> field <*> field <*> field

instance ToRow Location where
    toRow (Location latitide street longitude)
        = toRow (latitude, street, longitude)


instance FromRow Street where
    fromRow = Street <$> field <*> field

instance ToRow Street where
    toRow (Street street_id street_name)
        = toRow (street_id, street_name)

instance FromRow Outcome where
    fromRow = Outcome <$> field <*> field

instance ToRow Outcome where
    toRow (Outcome outcome_category date)
        = toRow (outcome_category, date)

initialiseDB :: IO Connection
initialiseDB = open "newhamCrime.sqlite"

-- createTables :: Connection -> IO ()
-- createTables conn = do
--     -- make 4 tables
--         execute_ conn "CREATE TABLE IF NOT EXISTS street_level_crimes (\
--             \category VARCHAR(80) NOT NULL, \
--             \persistent_id VARCHAR(80) NOT NULL, \
--             \month VARCHAR(80) NOT NULL, \
--             \location_id INTEGER NOT NULL, \
--             \context VARCHAR(80) NOT NULL, \
--             \id INTEGER NOT NULL, \
--             \location_type VARCHAR(80) NOT NULL, \
--             \location_subtype VARCHAR(80) NOT NULL, \
--             \outcome_id INTEGER\
--         \)"
--         execute_ conn "CREATE TABLE IF NOT EXISTS locations (\
--             \location_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, \
--             \latitude FLOAT NOT NULL, \
--             \street_id NOT NULL, \
--             \longitude FLOAT NOT NULL\
--         \)"
--         execute_ conn "CREATE TABLE IF NOT EXISTS streets (\
--             \street_id INTEGER PRIMARY KEY NOT NULL, \
--             \street_name VARCHAR(80) NOT NULL\
--         \)"
--         execute_ conn "CREATE TABLE IF NOT EXISTS outcomes (\
--             \outcome_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, \
--             \outcome_category VARCHAR(80) NOT NULL, \
--             \date VARCHAR(80) NOT NULL\
--         \)"

-- createRecord :: Connection -> Record -> IO ()
-- need to be checked
-- creteRecord conn record = do
--     let entry = Entry {
--         category_ = category record,
--         persistent_id_ = persistent_id record,
--         month_ = month record,
--         location_ = ,
--         context_ = context record,
--         api_id = id record,
--         location_type_ = location_type record,
--         location_subtype_ = location_subtype record,
--         outcome_status_ = outcome_status record
--     }
--     execute conn "INSERT INTO street_level_crimes VALUES (?,?,?,?,?,?,?,?,?)" entry

--saveRecords :: Connection -> [Record] -> IO ()
--saveRecords conn = mapM_ (createRecord conn)

--add queries here
