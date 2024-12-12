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

-- | The entry that is going in the street_level_crimes 
data Entry = Entry {
    -- | the type of crime that occured
    category_ :: String,
    -- | Either Force or BTP
    location_type_ :: String,
    -- | foreign key for the location
    location_id_ :: Int,
    -- | Extra information about the crime (if applicable. If not, it is left as "")
    context_ :: String,
    -- | Category of the outcome, dependent on outcome_status not being null
    outcome_category_ :: String,
    -- | DAte of the outcome, dependent on outcome_status not being null
    outcome_date_ :: String,
    -- | 64-character unique identifier for that crime
    persistent_id_ :: String,
    -- | ID of the crime for the API, not a police identifier
    api_id_ :: Int,
    -- | Filled when location_type is BTP, describes the type of location, "" if not BTP
    location_subtype_ :: String,
    -- | Month and Year of the crime in format (YYYY-MM)
    month_ :: String
} deriving (  Show      -- ^ For outputing the results
            , Generic   -- ^ Making it easier to write results without specifying fields
            )

-- | Schema for locations table
data Location = Location {
    -- | For the table, Primary Key for the location
    location_id :: Int,
    latitude_ :: String,
    -- | Unique Identifier of the street, foreign key that links to streets table
    street_id__ :: Int,
    longitude_ :: String
} deriving (  Show       -- ^ For outputting results
            , Generic    -- ^ Making it easier to write the results without specifying fields
            )

-- | Schema for streets table
data Street = Street {
    -- | unique identifier of the street, also used as primary key for streets table
    street_id_ :: Int,
    -- | name of the street
    street_name_ :: String
} deriving (  Show       -- ^ For outputting results
            , Generic    -- ^ Making it easier to write the results without specifying fields
            )

-- | Schema for outcome
data Outcome = Outcome {
    -- | The category of the outcome, may not be present for all crimes
    outcome_category__ :: String,
    -- | When the outcome occured, using the format (YYY-MM)
    date :: String
} deriving (  Show       -- ^ For outputting results
            , Generic    -- ^ Making it easier to write the results without specifying fields
            )

-- | Schema to be parsed in from JSON file
data Record = Record {
    -- | the type of crime that occured
    category :: String,
    -- | Either Force or BTP (British Transport Police)
    location_type :: String,
    latitude :: String,
    -- | unique identifier for the street
    street_id :: Int,
    -- | name of the street
    street_name :: String,
    longitude :: String,
    -- | additional information if needed, left as "" if not needed
    context :: String,
    -- | category of the outcome, dependent on outcome_status if present, if not then "N/A"
    outcome_category :: String,
    -- | date of the outcome, dependent on outcome_status if present, "N/A" if not
    outcome_date :: String,
    -- | 64-character unique identifier for that crime
    persistent_id :: String,
    -- | ID of the crime for the API, not a police identifier
    api_id :: Int,
    -- | Describes the type of location, "" if location_type is not BTP
    location_subtype :: String,
    -- | When the crime occured, format: YYYY-MM
    month :: String
} deriving (  Show       -- ^ For outputting results
            , Generic    -- ^ Making it easier to write the results without specifying fields
            )

-- | Keep the collection of records
newtype Records = Records {
    records :: [Record]
} deriving (  Show       -- ^ For outputting results
            , Generic    -- ^ Making it easier to write the results without specifying fields
            )