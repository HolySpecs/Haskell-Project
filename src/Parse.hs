-- This needs to be overhauled
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# OPTIONS_GHC -Wno-orphans #-}

module Parse (
    parseRecords
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8

renameFields "api_id" = "id"
renameFields "street_id" = "id"
renameFields other = other

customOptions :: Options
customOptions = defaultOptions {
    fieldLabelModifier = renameFields
}

instance FromJSON Street
instance FromJSON Location
instance FromJSON OutcomeStatus
instance FromJSON Record where
    parseJSON = genericParseJSON customOptions

instance FromJSON Records

parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

--can add more to change name of fields when being displayed
instance ToJSON Record where
    toJSON = genericToJSON customOptions
instance ToJSON Location
instance ToJSON Street
instance ToJSON OutcomeStatus
instance ToJSON Records