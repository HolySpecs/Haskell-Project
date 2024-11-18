-- taken from covid-project, change to match database
{-# LANGUAGE DeriveGeneric #-}

-- module Types (
--     Entry (..),
--     Country (..),
--     Record (..),
--     Records (..)
-- ) where

module Types (
    Entry (..),
    Category (..),
    Location (..),
    Street (..),
    Outcome (..),
    Record (..),
    Records (..)
) where

import GHC.Generics

-- table 1, entries of crime
-- ask if this is correct format
data Entry = Entry {
    category_ :: Category,
    persistent_id_ :: String,
    month_ :: String,
    location_ :: Location,
    context_ :: Maybe String,
    api_id :: String,
    location_type_ :: String,
    location_subtype_ :: String,
    outcome_status_ :: Outcome
} deriving (Show)

-- table 2, category of crime
data Category = Category {
    url :: String,
    category_name :: String
} deriving (Show)

-- table 3, locations of crimes
data Location = Location {
    latitude :: Float,
    street :: Street,
    longitude :: Float
} deriving (Show)

-- table 4, street information
data Street = Street {
    street_id :: String,
    street_name :: String
} deriving (Show)

-- table 5, outcome information
data Outcome = Outcome {
    outcome_category :: String,
    date :: String
} deriving (Show)

-- data directly from api
data Record = Record {
    category :: Category,
    persistent_id :: String,
    month :: String,
    location :: Location,
    context :: Maybe String,
    id :: String,
    location_type :: String,
    location_subtype :: String,
    outcome_status :: Outcome
} deriving (Show, Generic)

data Records = Records {
    records :: [Record]
} deriving (Show, Generic)
