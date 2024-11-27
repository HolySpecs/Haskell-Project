-- This is the example code from covid-project, please change as needed
{-# LANGUAGE DeriveGeneric #-}

module Parse (
    parseRecords,
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8
import Types (Records)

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
    parseJSON = genericParseJSON customOptions

instance FromJSON Records

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

--need to write function to generate data.json file