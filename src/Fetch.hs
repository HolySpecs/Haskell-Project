{-|
Module          : Fetch
Description     : Fetch API responses
Copyright       : (c) Nicholas Henryanto, 2024
Maintainer      : ec20260@qmul.ac.uk
-}

module Fetch (
    download
) where

import qualified Data.ByteString.Lazy.Char8 as L8
import Network.HTTP.Simple
import Control.Exception
import Data.Typeable
import Network.HTTP.Client.Conduit

type URL = String

-- | Define Custom errors for error handling
data CustomError = OtherError | FailedToConnect | TooLongToConnect | TooLongToRespond | BlankContent deriving (Show, Typeable)

-- | Given a url, send an API request and return a response
download :: URL -> IO (Either CustomError L8.ByteString)
download url = do
    request <- parseRequest url
    response <- try (httpLBS request)
    case response of 
        -- | If error was ConnectionTimeout
        Left (HttpExceptionRequest _ ConnectionTimeout) -> return $ Left TooLongToConnect
        -- | If the error was ConnectionFailure
        Left (HttpExceptionRequest _ (ConnectionFailure _)) -> return $ Left FailedToConnect
        -- | If the error was ResponseTimeout
        Left (HttpExceptionRequest _ ResponseTimeout) -> return $ Left TooLongToRespond
        -- | Any other error
        Left _ -> return $ Left OtherError
        Right res -> 
            -- | if the user enters an invalid number and it goes to here, return BlankContent
            if L8.null $ getResponseBody res
                then return $ Left BlankContent
                else return $ Right $ getResponseBody res

    