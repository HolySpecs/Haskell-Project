module Main where

import System.Environment
import System.IO

import Types
import Fetch
import Parse
import Database

--dunno if we need to use this function but here it is
fixPath :: URL -> String -> URL
fixPath url path
    | take 4 path == "http" = path
    | otherwise = url ++ path

main = do
    conn <- dbConnection
    args <- getArgs
    case args of
        ["create"] ->
        ["loaddata"] ->
        ["dumpdata"] ->
        -- add query option below
        _ -> syntaxError
    close conn

syntaxError = putStrLn
    "Usage: stack run -- [args]\n\
    \\n\
    \create                 create sqlite database and tables\n\
    \loaddata               download data from API and save to the database\n\
    \dumpdata               generate data.json file with all data on database\n\
    \<query> <query_args>   run some queries on the database\n"