{-|
Module          : Types
Description     : Denoting the types used and what fields are used
Copyright       : (c) Nicholas Henryanto, 2024
                  (c) Chidanand Nagappa Kesti, 2024
Maintainer      : ec20260@qmul.ac.uk

Group 24, Assigned the UK Police web api and getting the street
level crimes that occured in September 2024 in Newham.
-}

module Main where
import System.Environment
import System.IO
import Types
import Fetch
import Parse
import Database
import Text.Read

main :: IO ()
main = do
    args <- getArgs
    case args of
        -- | Make the sql database
        ["create"] -> do
            conn <- initialiseDB
            createTables conn
            hSetBuffering stdout NoBuffering
        -- | Ask the API for the JSON data and save it in SQLite DB
        ["loaddata", year, numMonth] -> do
            conn <- initialiseDB
            -- | Get the crimes that occured in the area of Newham
            -- [51.585,0.030:51.492,-0.051:51.498,0.124]
            let url = "https://data.police.uk/api/crimes-street/all-crime?date="++ year ++ "-"++ numMonth ++"&poly=51.585,0.030:51.492,-0.051:51.498,0.124"
            print "Downloading"
            -- | Download the JSON data from the API url
            result <- download url
            case result of
                Left err -> print $ "Error Encountered: " ++ show err
                Right json -> do
                    print "Parsing..."
                    print "Parsing..."
                    -- | Parse the data and save it to the SQLite DB
                    case parseRecords json of
                        Left err -> print err
                        Right recs -> do
                            print "Saving on DB..."
                            let firstFew = take 100000 (records recs)
                            saveRecords conn firstFew
                            print "Saved!"
        -- | delete the database file
        ["delete"] -> do
            removeDB
        -- | obtain all the data from each table and save them in their own file
        ["dumpdata", tableName] -> do
            conn <- initialiseDB
            case tableName of
                "streets" -> do
                    -- streets
                    print "Fetching streets data"
                    streetsData <- getStreetsData conn
                    display $ take 100 streetsData
                    saveToFile "streets.json" streetsData
                    print "streets table saved to streets.json"
                "locations" -> do
                    -- locations
                    print "Fetching locations data"
                    locationsData <- getLocationsData conn
                    display $ take 100 locationsData
                    saveToFile "locations.json" locationsData
                    print "locations table saved to locations.json"
                "street_level_crimes" -> do
                    -- street_level_crimes
                    print "Fetching street_level_crimes data"
                    entriesData <- getEntriesData conn
                    display $ take 100 entriesData
                    saveToFile "street_level_crimes.json" entriesData
                    print "street_level_crimes table saved to street_level_crimes.json"
                "all" -> do
                    print "Fetching all data"
                    streetsData <- getStreetsData conn
                    locationsData <- getLocationsData conn
                    entriesData <- getEntriesData conn
                    saveToFile "streets.json" streetsData
                    saveToFile "locations.json" locationsData
                    saveToFile "street_level_crimes.json" entriesData
                    print "streets.json, locations.json and street_level_crimes.json produced"
                _ -> print "Not Valid input. Acceptable: streets, locations, street_level_crimes, all"
        ["date", year, numMonth] -> do
            conn <- initialiseDB
            let yearMonth = year ++ "-" ++ numMonth
            entries <- queryCrimesDate conn yearMonth
            display entries
        -- | Given a category, return crimes with that category
        ["category", categoryName] -> do
            conn <- initialiseDB
            entries <- queryCategoryAllEntries conn categoryName
            mapM_ print entries
        -- | Group and display the categories in the street_level_crimes table
        ["categorycount"] -> do
            conn <- initialiseDB
            queryCategoryTotalEntries conn
        ["crimesbystreetid", streetid] -> do
            case readMaybe streetid :: Maybe Int of
                Just x -> do
                        conn <- initialiseDB
                        -- function to get the results
                        entries <- queryCrimesStreetID conn x
                        display entries
                Nothing -> print "Enter an integer number for streetid"
        _ -> syntaxError

-- | Terminal Usage Instructions
syntaxError :: IO ()
syntaxError = putStrLn
    "Usage: stack run -- [args]\n\
    \\n\
    \create                                 create sqlite database and tables\n\
    \loaddata <year> <month>                download data from API and save to the database, providing year and month number (e.g. 2024 09)\n\
    \dumpdata <tableName>                   generate json data files for tableName. Acceptable inputs: streets, locations, street_level_crimes, all\n\
    \delete                                 delete sqlite database file\n\
    \date <year> <month>                    print all entries for a given year and month (e.g. 2024 09)\n\
    \categorycount                          show the amount of crime categories stored in street_level_crimes\n\
    \category <categoryName>                print all entries for a given category (e.g. anti-social-behaviour)\n\
    \crimesbystreetid <streetid>            print all entries given streetid (must be int)"