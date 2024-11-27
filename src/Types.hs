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
-}
data Entry = Entry {
    category_ :: String,
    location_type_ :: String,
    location_ :: Location,
    context_ ::  String,
    outcome_status_ :: Maybe Outcome,
    persistent_id_ :: String,
    api_id :: Int,
    location_subtype_ :: String,
    month_ :: String
} deriving (Show)

-- table 3, locations of crimes
data Location = Location {
    latitude :: String,
    street_id_ :: Street,
    longitude :: String
} deriving (Show)

-- table 4, street information
data Street = Street {
    street_id :: Int,
    street_name :: String
} deriving (Show)

-- table 5, outcome information
-- debatable if this needs to be a table
data Outcome = Outcome {
    outcome_id :: Int,
    outcome_category :: String,
    date :: String
} deriving (Show)

-- This needs to be investigates, there's no "Records" in police api
-- data directly from api
data Record = Record {
    category :: String,
    persistent_id :: String,
    month :: String,
    location :: Location,
    context :: String,
    id :: String,
    location_type :: String,
    location_subtype :: String,
    outcome_status :: Maybe Outcome
} deriving (Show, Generic)

data Records = Records {
    records :: [Record]
} deriving (Show, Generic)


-- location: 
