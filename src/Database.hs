module Database where

{-# LANGUAGE OverloadedStrings #-}

-- See more Database.SQLite.Simple examples at
-- https://hackage.haskell.org/package/sqlite-simple-0.4.18.0/docs/Database-SQLite-Simple.html

import Types
import Database.SQLite.Simple
import Database.SQLite.Simple.Internal
import Control.Applicative
import Database.SQLite.Simple.FromRow
import Database.SQLite.Simple.ToRow

instance FromRow Record where
    fromRow = Record <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

instance FromRow Category where
    fromRow = Record <$> field <*> field

instance ToRow Category where
    toRow (Category )