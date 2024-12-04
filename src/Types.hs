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
    Record (..),
    Records (..)
) where
import GHC.Generics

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
    outcome_status: {
        outcome:
        date
        }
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
    location_id_ :: Int,
    context_ :: String,
    outcome_status_ :: String,
    outcome_category_ :: String,
    outcome_date_ :: String,
    persistent_id_ :: String,
    api_id_ :: Int,
    location_subtype_ :: String,
    month_ :: String
} deriving (Show)

-- table 3, locations of crimes
data Location = Location {
    location_id :: Int,
    latitude_ :: String,
    street_id__ :: Int,
    longitude_ :: String
} deriving (Show)

-- table 4, street information
data Street = Street {
    street_id_ :: Int,
    street_name_ :: String
} deriving (Show)

-- This needs to be investigates, there's no "Records" in police api
-- data directly from api
data Record = Record {
    category :: String,
    location_type :: String,
    latitude :: String,
    street_id :: Int,
    street_name :: String,
    longitude :: String,
    context :: String,
    outcome_status :: String,
    outcome_category :: String,
    outcome_date :: String,
    persistent_id :: String,
    api_id :: Int,
    location_subtype :: String,
    month :: String 
} deriving (Show)

data Records = Records {
    records :: [Record]
} deriving (Show, Generic)


-- location: 
