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

renameFields "api_id" = "id"
renameFields "street_id" = "id"
renameFields other = other

customOptions :: Options
customOptions = defaultOptions {
    fieldLabelModifier = renameFields
}

instance FromJSON Street
instance FromJSON Location
--instance FromJSON OutcomeStatus
instance FromJSON Record where
    parseJSON = withObject "record" $ \o -> do
        category <- o .: "category"
        location_type <- o .: "location_type"

        locationO <- o .: "location"
        latitude <- locationO .: "latitude"
        streetO <- locationO .: "street"
        street_id <- streetO .: "id"
        street_name <- streetO .: "name"
        longitude <- locationO .: "longitude"

        context <- o .: "context"
        --outcome_status <- o .:? "outcome"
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
instance ToJSON Record where
    toJSON = genericToJSON customOptions
instance ToJSON Location
instance ToJSON Street
--instance ToJSON OutcomeStatus
instance ToJSON Records