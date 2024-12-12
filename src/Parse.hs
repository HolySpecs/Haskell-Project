{-|
Module          : Parse
Description     : Read JSON data via Aeson
Copyright       : (c) Nicholas Henryanto, 2024
Maintainer      : ec20260@qmul.ac.uk
-}
{-# LANGUAGE OverloadedStrings, RecordWildCards #-}
{-# OPTIONS_GHC -Wno-orphans #-}

module Parse (
    parseRecords,
    saveToFile,
    display
) where

import Types
import Data.Aeson
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Vector as V
import Data.Aeson.Encode.Pretty

instance FromJSON Street -- ^ Obtain data, using generics
instance FromJSON Location -- ^ Obtain data, using generics
instance FromJSON Entry -- ^ Obtain data, using generics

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

-- | parser
parseRecords :: L8.ByteString -> Either String Records
parseRecords json = eitherDecode json :: Either String Records

instance ToJSON Record -- ^ Display the data as JSON using generics
instance ToJSON Location -- ^ Display the data as JSON using generics
instance ToJSON Street -- ^ Display the data as JSON using generics
instance ToJSON Records -- ^ Display the data as JSON using generics
instance ToJSON Entry -- ^ Display the data as JSON using generics

-- | class that lets the user see the data and savable
class Savable a where
    -- | function to save a given table as a json file
    saveToFile :: FilePath -> a -> IO ()
    -- | display the result to the user using aeson-pretty
    display :: a -> IO ()

-- | instance for Entry
instance Savable Entry where
    saveToFile filePath entries = L8.writeFile filePath (encodePretty entries)
    display entries = L8.putStrLn $ encodePretty entries

-- | instance for Location
instance Savable Location where
    saveToFile filePath locations = L8.writeFile filePath (encodePretty locations)
    display locations = L8.putStrLn $ encodePretty locations

-- | instance for Street
instance Savable Street where
    saveToFile filePath streets = L8.writeFile filePath (encodePretty streets)
    display streets = L8.putStrLn $ encodePretty streets

-- | instance when we have a list of items
instance ToJSON a => Savable [a] where
    saveToFile filePath items = L8.writeFile filePath (encodePretty items)
    display items = L8.putStrLn $ encodePretty items