{-|
Module          : Parse
Description     : Read JSON data via Aeson
Copyright       : (c) Nicholas Henryanto, 2024
Maintainer      : ec20260@qmul.ac.uk
-}
{-# LANGUAGE OverloadedStrings, RecordWildCards #-}
{-# OPTIONS_GHC -Wno-orphans #-}

module Parse (
    parseRecords
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Vector as V

instance FromJSON Street
instance FromJSON Location

-- | Parse one record from the JSON file
instance FromJSON Record where
    parseJSON = withObject "record" $ \o -> do
        -- | Fields that are easy to read
        category <- o .: "category"
        location_type <- o .: "location_type"
        context <- o .: "context"
        persistent_id <- o .: "persistent_id"
        api_id <- o .: "id"
        location_subtype <- o .: "location_subtype"
        month <- o .: "month"

        -- | Fields that are objects and contain elements
        locationO <- o .: "location"
        streetO <- locationO .: "street"
        -- | Outcome is differently because it can be null or has category and date in it
        outcomeO <- o .:? "outcome_status"  

        -- | Obtaining fields from the objects
        latitude <- locationO .: "latitude"
        street_id <- streetO .: "id"
        street_name <- streetO .: "name"
        longitude <- locationO .: "longitude"
        -- | If outcome does exist then fill these fields in. If not, mark it as "N/A"
        outcome_category <- case outcomeO of
            Just x -> x .:? "category" .!= "N/A"
            Nothing -> return "N/A"
        outcome_date <- case outcomeO of
            Just x -> x .:? "date" .!= "N/A"
            Nothing -> return "N/A"
        return Record{..}

-- | Go through the array of records
instance FromJSON Records where
    parseJSON = withArray "Records" $ \arr -> do
        records <- mapM parseJSON (V.toList arr)
        return $ Records records

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

-- | Display the data as JSON
instance ToJSON Record
instance ToJSON Location
instance ToJSON Street
instance ToJSON Records