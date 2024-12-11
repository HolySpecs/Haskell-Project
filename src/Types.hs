{-|
Module          : Types
Description     : Denoting the types used and what fields are used
Copyright       : (c) Nicholas Henryanto, 2024
Maintainer      : ec20260@qmul.ac.uk
-}

{-# LANGUAGE DeriveGeneric #-}

module Types (
    Entry (..),
    Location (..),
    Street (..),
    Outcome (..),
    Record (..),
    Records (..)
) where
import GHC.Generics

-- | The entry that is going in the street_level_crimes table
data Entry = Entry {
    category_ :: String,
    location_type_ :: String,
    location_id_ :: Int,
    context_ :: String,
    outcome_category_ :: String,
    outcome_date_ :: String,
    persistent_id_ :: String,
    api_id_ :: Int,
    location_subtype_ :: String,
    month_ :: String
} deriving (Show, Generic)

-- | Schema for locations table
data Location = Location {
    location_id :: Int,
    latitude_ :: String,
    street_id__ :: Int,
    longitude_ :: String
} deriving (Show, Generic)

-- | Schema for streets table
data Street = Street {
    street_id_ :: Int,
    street_name_ :: String
} deriving (Show, Generic)

-- | Schema for outcome
data Outcome = Outcome {
    outcome_category__ :: String,
    date :: String
} deriving (Show, Generic)

-- | Schema to be parsed in from JSON file
data Record = Record {
    category :: String,
    location_type :: String,
    latitude :: String,
    street_id :: Int,
    street_name :: String,
    longitude :: String,
    context :: String,
    outcome_category :: String,
    outcome_date :: String,
    persistent_id :: String,
    api_id :: Int,
    location_subtype :: String,
    month :: String
} deriving (Show, Generic)

-- | Keep the collection of records
newtype Records = Records {
    records :: [Record]
} deriving (Show, Generic)