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

-- add the custom options here
customOptions = defaultOptions {
    fieldLabelModifer = renameFields
}

instance FromJSON Record where
    parseJSON = genericParseJSON customOptions

instance FromJSON Records

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records