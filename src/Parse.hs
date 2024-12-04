-- This needs to be overhauled
{-# LANGUAGE RecordWildCards #-}

module Parse (
    parseRecords
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8

-- f doing it like coivd project, I am using https://web.archive.org/web/20201121162141mp_/https://artyom.me/aeson#records-and-json as a reference
--needs investigating
instance FromJSON Record where
    parseJSON = withObject "Record" $ \a -> do
        -- straightforward fields
        category <- a .: "category"
        location_type <- a .: "location_type"
        context <- a .: "street"
        persistent_id <- a .: "persistent_id"
        api_id <- "id"
        location_subtype <- "location_subtype"
        month <- "month"

        --objects
        locationA <- a .: "location"
        streetA <- locationA .: "street"
        outcome_status <- a .:? "outcome_status" .!= "N/A"

        --deconstruct the objects
        latitude <- locationA .: "latitude"
        street_id <- streetA .: "id"
        street_name <- streetA .: "name"
        longitude <- locationA .: "longitude"
        outcome_category <- outcome_status .:? "category" .!= "N/A"
        outcome_date <- outcome_status .:? "date" .!= "N/A"
        return Record{..}

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

--can add more to change name of fields when being displayed
instance ToJSON Record
instance ToJSON Location
instance ToJSON Street