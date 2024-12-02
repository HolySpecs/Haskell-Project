-- This needs to be changed slightly
{-# LANGUAGE DeriveGeneric #-}

-- module Types (
--     Entry (..),
--     Country (..),
--     Record (..),
--     Records (..)
-- ) where

module Types (
    Entry (..),
    Location (..),
    Street (..),
    Outcome (..),
    Record (..),
    Records (..)
) where
import GHC.Generics
import Data.ByteString (StrictByteString)

-- table 1, entries of crime
-- ask if this is correct format
{-
data entry format
entry: {
    category: String
    location_type: String
    location: {
        Latitude: String
        street: {
            id: int
            name: String
        }
        longitude: String
    }
    context: String
    outcome_status: Maybe String
    persistent_id: String
    id: int
    location_subtype: String
    month: String
}

idea:
first, go from nested to not nested
then make the tables like covid


-}
-- data Entry = Entry {
--     category_ :: String,
--     location_type_ :: String,
--     location_ :: String,
--     context_ ::  String,
--     outcome_status_ :: Maybe String,
--     persistent_id_ :: String,
--     api_id :: Int,
--     location_subtype_ :: String,
--     month_ :: String
-- } deriving (Show)

data Entry = Entry {
    category_ :: String,
    location_type_ :: String,
    location_street_id_ :: String,
    context_ :: String,
    outcome_status_category_ :: String,
    persistent_id_ :: String,
    api_id_ :: Int,
    location_subtype_ :: String,
    month_ :: String
} deriving (Show)

-- table 3, locations of crimes
data Location = Location {
    latitude :: String,
    street_id_ :: String,
    longitude :: String
} deriving (Show)

-- table 4, street information
data Street = Street {
    street_id :: Int,
    street_name_ :: String
} deriving (Show)

-- table 5, outcome information
-- debatable if this needs to be a table
data Outcome = Outcome {
    outcome_category_ :: String,
    date :: String
} deriving (Show)

-- This needs to be investigates, there's no "Records" in police api
-- data directly from api
data Record = Record {
    category :: String,
    location_type :: String,
    location_lat :: String,
    location_street_id :: Int,
    street_name :: String,
    location_long :: String,
    context :: String,
    outcome_status :: Maybe String,
    outcome_category :: Maybe String,
    outocme_date :: Maybe String,
    persistent_id :: String,
    id :: Int,
    location_subtype :: String,
    month :: String 
} deriving (Show)

data Records = Records {
    records :: [Record]
} deriving (Show, Generic)


-- location: 
