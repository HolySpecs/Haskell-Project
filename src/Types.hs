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

data Entry = Entry {
    category_ :: String,
    location_type_ :: String,
    location_id_ :: Int,
    context_ :: String,
    --outcome_status_ :: Maybe String,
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
} deriving (Show, Generic)

-- table 4, street information
data Street = Street {
    street_id_ :: Int,
    street_name_ :: String
} deriving (Show, Generic)

data Outcome = Outcome {
    outcome_category__ :: String,
    date :: String
} deriving (Show, Generic)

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


newtype Records = Records {
    records :: [Record]
} deriving (Show, Generic)


-- location: 
