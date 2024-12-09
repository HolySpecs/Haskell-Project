{-|
Module          : Types
Description     : Denoting the types used and what fields are used
Copyright       : (c) Nicholas Henryanto, 2024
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
    ( createTables,
      initialiseDB,
      removeDB,
      saveRecords,
      queryCategoryTotalEntries,
      queryCategoryAllEntries, getStreetsData, getLocationsData, getEntriesData)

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
        ["loaddata"] -> do
            conn <- initialiseDB
            -- | Get the crimes that occured in the area of Newham
            -- On September 2024 with latitude longitude of
            -- [51.585,0.030:51.492,-0.051:51.498,0.124]
            let url = "https://data.police.uk/api/crimes-street/all-crime?date=2024-09&poly=51.585,0.030:51.492,-0.051:51.498,0.124"
            print "Downloading"
            -- | Download the JSON data from the API url
            json <- download url
            print "Parsing..."
            -- | Parse the data and save it to the SQLite DB
            case (parseRecords json) of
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
        ["dumpdata"] -> do
            conn <- initialiseDB
            -- streets
            print "Fetching streets data"
            streetsData <- getStreetsData conn
            display $ take 100 streetsData
            saveToFile "streets.json" streetsData
            print "streets table saved to streets.json"
            -- locations
            print "Fetching locations data"
            locationsData <- getLocationsData conn
            display $ take 100 locationsData
            saveToFile "locations.json" locationsData
            print "locations table saved to locations.json"
            -- street_level_crimes
            print "Fetching street_level_crimes data"
            entriesData <- getEntriesData conn
            display $ take 100 entriesData
            saveToFile "street_level_crimes.json" entriesData
            print "street_level_crimes table saved to street_level_crimes.json"

        -- | Given a category, return crimes with that category
        ["category", categoryName] -> do
            conn <- initialiseDB
            entries <- queryCategoryAllEntries conn categoryName
            mapM_ print entries
        -- | Group and display the categories in the street_level_crimes table
        ["categorycount"] -> do
            conn <- initialiseDB
            queryCategoryTotalEntries conn

        _ -> syntaxError

-- | Terminal Usage Instructions
syntaxError :: IO ()
syntaxError = putStrLn
    "Usage: stack run -- [args]\n\
    \\n\
    \create                                 create sqlite database and tables\n\
    \loaddata                               download data from API and save to the database\n\
    \dumpdata                               generate data.json file with all data on database\n\
    \delete                                 delete sqlite database file\n\
    \category <categoryName>                Print all entries for a given category (e.g. anti-social-behaviour)\n\
    \categorycount                          show the amount of crime categories stored in street_level_crimes\n\
    \<query> <query_args>                   run some queries on the database\n"