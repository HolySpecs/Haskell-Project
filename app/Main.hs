module Main where

import System.Environment
import System.IO

import Types
import Fetch
import Parse
import Database

main :: IO ()
main = do
    --conn <- dbConnection
    args <- getArgs
    case args of
        ["create"] -> do
            conn <- initialiseDB
            createTables conn
            hSetBuffering stdout NoBuffering
        -- ["loaddata"] -> do
        --     conn <- initialiseDB
        --     let url = "https://data.police.uk/api/crimes-street/"
        -- ["dumpdata"] ->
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