# haskell-project, Group 24
Implementation of a stack-based Haskell app for harvesting information from the web and saving it on an sqlite database.

## Group Specific things
For our group, we will be using Street-level crimes.

## Main tasks
The main tasks are as follows:
- We will be using the UK Police web api to get our data (https://data.police.uk/docs/)
- Write one module that defines the Haskell data types you are using (Types.hs)
- Write another module that defines a function for downloading JSON documents from the web API (Fetch.hs)
- Write another module that parses the downloaded data into the given Haskell datatype (Parse.hs)
- Write a module (Database.hs) that creates DB tables, saves/retrieves data from/to a database using again the appropriate Haskell data types
- Your parsing module (Parse.hs) should also provide a function that generates a JSON representation of your Haskell data and writes to a file.
- Your main function in Main.hs should provide the following commands:
	Command 	Action

	stack run -- create

		create sqlite database and tables

	stack run -- loaddata

		download data from API and save to the database

	stack run -- dumpdata

		generate data.json file with all data on database

	stack run -- <query> <query_arguments>

		run some queries on the database (your choice)
- Comment your code using haddock notation so that haddock documentation can be automatically generated for your app.
- Come up and implement an extra challenging feature (on top of the requirements above) that demonstrates additional technical ability (required for full marks).
- Write a 1-2 page(s) report explaining what your app does, how to run it, and justify any design choices you have had to make. If you have implemented an extra feature, explain what that feature is, why it was challenging to implement, and what extra technical abilities were required.
