-- some parts are taken from covid-project, please add more for relavent database
{-# LANGUAGE OverloadedStrings #-}


-- add depending on the functions that we need
-- module Database (

-- ) where

import Types
import Database.SQLite.Simple
import Database.SQLite.Simple.Internal
import Control.Applicative
import Database.SQLite.Simple.FromRow
import Database.SQLite.Simple.ToRow