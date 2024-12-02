module Main where
import System.Environment
import System.IO
import Types
import Fetch
import Parse
import Database

-- need to add more to loaddata and maybe fix the database and parse functions
main :: IO ()
main = do
    --conn <- dbConnection
    args <- getArgs
    case args of
        -- make the sql database
        ["create"] -> do
            conn <- initialiseDB
            createTables conn
            hSetBuffering stdout NoBuffering
        -- load crime data
        ["loaddata"] -> do
            conn <- initialiseDB
            -- get the crimes that occured in the area of newham
            -- september 2024
            -- [51.585,0.030:51.492,-0.051:51.498,0.124]
            let url = "https://data.police.uk/api/crimes-street/all-crime?date=2024-09&poly=51.585,0.030:51.492,-0.051:51.498,0.124"
            print "Downloading"
            -- io action
            json <- download url
            print "Parsing..."
            -- where the parse and database occurs
            case (parseRecords json) of
                Left err -> print err
                Right recs -> do
                    print "Saving on DB..."
                    let firstFew = take 100000 (records recs)
                    saveRecords conn firstFew
                    print "Saved!"
        --["dumpdata"] -> do

        -- add query option below
        _ -> syntaxError

syntaxError :: IO ()
syntaxError = putStrLn
    "Usage: stack run -- [args]\n\
    \\n\
    \create                 create sqlite database and tables\n\
    \loaddata               download data from API and save to the database\n\
    \dumpdata               generate data.json file with all data on database\n\
    \<query> <query_args>   run some queries on the database\n"