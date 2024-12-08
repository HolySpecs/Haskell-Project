-- This needs to be overhauled
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# OPTIONS_GHC -Wno-orphans #-}
{-# LANGUAGE RecordWildCards #-}

module Parse (
    parseRecords
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Vector as V

instance FromJSON Street
instance FromJSON Location
--instance FromJSON OutcomeStatus

instance FromJSON Record where
    parseJSON = withObject "record" $ \o -> do
        -- normal fields
        category <- o .: "category"
        location_type <- o .: "location_type"

        --objects
        locationO <- o .: "location"
        streetO <- locationO .: "street"
        outcomeO <- o .:? "outcome_status"

        --dealing with objects
        latitude <- locationO .: "latitude"
        street_id <- streetO .: "id"
        street_name <- streetO .: "name"
        longitude <- locationO .: "longitude"
        outcome_category <- case outcomeO of
            Just x -> x .:? "category" .!= "N/A"
            Nothing -> return "N/A"
        
        outcome_date <- case outcomeO of
            Just x -> x .:? "date" .!= "N/A"
            Nothing -> return "N/A"

        context <- o .: "context"
        persistent_id <- o .: "persistent_id"
        api_id <- o .: "id"
        location_subtype <- o .: "location_subtype"
        month <- o .: "month"
        return Record{..}

instance FromJSON Records where
    parseJSON = withArray "Records" $ \arr -> do
        records <- mapM parseJSON (V.toList arr)
        return $ Records records

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

--can add more to change name of fields when being displayed
instance ToJSON Record
instance ToJSON Location
instance ToJSON Street
--instance ToJSON OutcomeStatus
instance ToJSON Records