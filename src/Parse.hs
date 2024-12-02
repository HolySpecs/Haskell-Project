-- This needs to be overhauled
{-# LANGUAGE DeriveGeneric #-}

module Parse (
    parseRecords,
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8

-- rename fields if needed
-- eg: renameFields "date" = "dateRep"
-- format: renameFields <field name in haskell> = <field name in json>

renameFields "street_name" = "name"
renameFields "outcome_category" = "category"

--these ones are conflicting, need investigating
--renameFields "api_id" = "id"
--renameFields "street_id" = "location.street.id"

-- add the custom options here
customOptions = defaultOptions {
    fieldLabelModifier = renameFields
}

instance FromJSON Record where
    parseJSON = withObject "Record" $ \a -> do
        -- straightforward fields
        category <- a .: "category"
        location_type <- a .: "location_type"
        context <- a .: "street"
        persistent_id <- a .: "persistent_id"
        id <- "id"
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
        outcome_category <- outcome_status .: "category"
        outcome_date <- outcome_status .: "date"

    return Record{..}


parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

--need to write function to generate data.json file
instance ToJSON Record where
    toJSON Record{..} = object [

    ]