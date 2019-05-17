//
//  SQLiteWrapper.swift
//  My Trip Assistant
//
//  Created by Txus C on 25.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import Foundation
import SQLite3

class SQLiteWrapper: NSObject {
    
    internal let SQLITE_STATIC = unsafeBitCast(0, to: sqlite3_destructor_type.self)
    internal let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
    
    static let sharedInstance = SQLiteWrapper()
    
    fileprivate var _dbInstance: OpaquePointer?
    fileprivate var _lastError = ""
    
    ///Singleton
    fileprivate override init() {
        super.init()
    }
    
    ///We try to initialize a DB existing on the users folder (or we create a new one if it didnt existed before)
    ///
    /// - Parameter dbName: Name of the Db to open or create
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func initWithDBName(_ dbName: String) -> (Bool,String) {
        let localURL = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(dbName)
        
        if !FileManager.default.fileExists(atPath: localURL.path)
        {
            _ = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
                .appendingPathComponent(dbName)
        }
        
        if sqlite3_open(localURL.path, &_dbInstance) != SQLITE_OK {
            print("Error opening database")
            return (false,"Error opening database")
        } else {
            return (true,"")
        }
    }
    
    // MARK: *************** TABLE Operations ********************
    /**/
    
    /// We try to create a table on the database with the given Name and columns.
    ///
    /// - Parameters:
    ///   - tableName: Name of the table
    ///   - columns: Fields that will form the table (ex. "id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, age INTEGER ...")
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func createTableWithName(_ tableName:String, andColumns columns:String) -> (Bool,String) {
        if let db = self._dbInstance {
            if sqlite3_exec(db, "CREATE TABLE IF NOT EXISTS \(tableName) (\(columns))", nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error creating table: \(errmsg)")
                return (false,"Error creating table: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// Function that tries to delete an existing table of the database
    ///
    /// - Parameter tableName: Name of the table to delete
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func deleteTableWithName(_ tableName: String) -> (Bool, String) {
        if let db = self._dbInstance {
            if sqlite3_exec(db, "DROP TABLE IF EXISTS \(tableName)", nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error deleting table: \(errmsg)")
                return (false,"Error deleting table: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// Function that looks on the database if a table already exists
    ///
    /// - Parameter tableName: Name of the table to check
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred), another Bool with the result of the operation (if it succeded) TRUE -> Table exists, False Table does not exists and a String with the error that caused the operation to fail
    func checkTableExists(_ tableName: String) -> (Bool,Bool,String) {
        if let db = self._dbInstance {
            //statement pointer
            var stmt:OpaquePointer?
            var value = ""
            
            //preparing the query
            if sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table' AND name='\(tableName)'", -1, &stmt, nil) != SQLITE_OK{
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error preparing search \(errmsg)")
                return (false,false,"Error preparing search \(errmsg)")
            }
            
            //traversing through all the records
            if(sqlite3_step(stmt) == SQLITE_ROW){
                if let lala = getColumnValueForSQLStatement(stmt, andColumnNumber: 0, andValueType: "String") as? String {
                    value = lala
                }
            }
            
            if(value != ""){
                stmt = nil
                return (true,true,"")
            } else {
                stmt = nil
                return (true,false,"")
            }
        } else {
            return (false,false,"Database not oppened")
        }
    }
    
    // MARK: ***************** INDEX OPERATIONS **************
    /**/
    
    /// Function that creates an index on a specified table/column
    ///
    /// - Parameters:
    ///   - indexName: Name of the index we want to create
    ///   - tableName: Name of the table where we want to create the index
    ///   - columnName: Column name(s) of the field where we want to create the index
    ///   - uniqueValues: Values on the column must be Unique
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func createIndexWithName(_ indexName:String, onTable tableName:String, andColumn columnName:String, uniqueValues unique:Bool) -> (Bool, String) {
        if let db = self._dbInstance {
            let strQuery = unique ? "CREATE UNIQUE INDEX \(indexName) ON \(tableName) (\(columnName))" : "CREATE INDEX \(indexName) ON \(tableName) (\(columnName))"
            if sqlite3_exec(db, strQuery, nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error creating index: \(errmsg)")
                return (false,"Error creating index: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// Function that tries to delete an existing index of the database
    ///
    /// - Parameter indexName: Name of the index to delete
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func deleteIndexWithName(_ indexName: String) -> (Bool, String) {
        if let db = self._dbInstance {
            if sqlite3_exec(db, "DROP INDEX IF EXISTS \(indexName)", nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error deleting index: \(errmsg)")
                return (false,"Error deleting index: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// Function that looks on the database if a index already exists
    ///
    /// - Parameter indexName: Name of the index to check
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred), another Bool with the result of the operation (if it succeded) TRUE -> Table exists, False Table does not exists and a String with the error that caused the operation to fail
    func checkIndexExists(_ indexName: String) -> (Bool,Bool,String) {
        if let db = self._dbInstance {
            //statement pointer
            var stmt:OpaquePointer?
            var value = ""
            
            //preparing the query
            if sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='index' AND name='\(indexName)'", -1, &stmt, nil) != SQLITE_OK{
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error preparing search \(errmsg)")
                return (false,false,"Error preparing search \(errmsg)")
            }
            
            //traversing through all the records
            if(sqlite3_step(stmt) == SQLITE_ROW){
                if let lala = getColumnValueForSQLStatement(stmt, andColumnNumber: 0, andValueType: "String") as? String {
                    value = lala
                }
            }
            
            if(value != ""){
                stmt = nil
                return (true,true,"")
            } else {
                stmt = nil
                return (true,false,"")
            }
        } else {
            return (false,false,"Database not oppened")
        }
    }
    
    //MARK: **************** ROW Operations ********************
    /**/
    
    /// We try to insert into an existing table the given columns and values for a row
    ///
    /// - Parameters:
    ///   - tableName: Name of the Table where we want to insert the rows
    ///   - columns: Column names for the values we want to insert splitted with ",". Ex (name,age,city)
    ///   - values: Array of values of the columns that we want to add on the appropiate type
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func insertRowInTable(_ tableName:String, withColumnNames columns:String, andValues values:[Any]) -> (Bool,String) {
        if let db = self._dbInstance {
            //creating a statement
            var stmt: OpaquePointer?
            //the insert query
            //let queryString = "INSERT INTO Heroes (name, powerrank) VALUES (?,?)"
            var queryString = "INSERT INTO \(tableName) (\(columns)) VALUES ("
            
            for _ in 0 ..< values.count {
                queryString = queryString + "?,"
            }
            queryString = (queryString + ")").replacingOccurrences(of: ",)", with: ")")
            
            //preparing the query
            if sqlite3_prepare_v2(db, queryString, -1, &stmt, nil) != SQLITE_OK{
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error preparing insert: \(errmsg)")
                return (false,"Error preparing insert: \(errmsg)")
            }
            
            //binding the parameters
            for i in 0 ..< values.count {
//                print( type(of: values[i]))
                if values[i] is String {
                    if sqlite3_bind_text(stmt, Int32(i+1), values[i] as! String, -1, SQLITE_TRANSIENT) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding string: \(errmsg)")
                        return (false,"failure binding string: \(errmsg)")
                    }
                } else if values[i] is Int {
                        if sqlite3_bind_int(stmt, Int32(i+1), Int32(values[i] as! Int)) != SQLITE_OK{
                            let errmsg = String(cString: sqlite3_errmsg(db)!)
                            print("failure binding Int: \(errmsg)")
                            return (false,"failure binding Int: \(errmsg)")
                        }
                } else if values[i] is Double {
                        if sqlite3_bind_double(stmt, Int32(i+1), values[i] as! Double) != SQLITE_OK{
                            let errmsg = String(cString: sqlite3_errmsg(db)!)
                            print("failure binding Double: \(errmsg)")
                            return (false,"failure binding Double: \(errmsg)")
                        }
                } else if values[i] is Float {
                        if sqlite3_bind_double(stmt, Int32(i+1), Double(values[i] as! Float)) != SQLITE_OK{
                            let errmsg = String(cString: sqlite3_errmsg(db)!)
                            print("failure binding Float: \(errmsg)")
                            return (false,"failure binding Float: \(errmsg)")
                        }
                } else if values[i] is Bool {
                        let val = (values[i] as! Bool) == true ? 1 : 0
                        if sqlite3_bind_int(stmt, Int32(i+1), Int32(val)) != SQLITE_OK{
                            let errmsg = String(cString: sqlite3_errmsg(db)!)
                            print("failure binding Bool: \(errmsg)")
                            return (false,"failure binding Bool: \(errmsg)")
                        }
                } else if values[i] is Date {
                        if sqlite3_bind_text(stmt, Int32(i+1), (values[i] as! Date).dateToFormattedString(),-1,SQLITE_TRANSIENT) != SQLITE_OK{
                            let errmsg = String(cString: sqlite3_errmsg(db)!)
                            print("failure binding Date: \(errmsg)")
                            return (false,"failure binding Date: \(errmsg)")
                        }
                }
            }            
            
            //executing the query to insert values
            if sqlite3_step(stmt) != SQLITE_DONE {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("failure inserting ROW: \(errmsg)")
                stmt = nil
                return (false,"Failure inserting Row: \(errmsg)")
            } else {
                stmt = nil
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// We try to update into an existing table the given columns and values for a row
    ///
    /// - Parameters:
    ///   - tableName: Name of the Table where we want to insert the rows
    ///   - columns: Array of strings with the Column names for the values we want to update. Ex ["name","age","city"]
    ///   - values: Array of values of the columns that we want to add on the appropiate type
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func updateRowInTable(_ tableName:String, withColumnNames columns:[String], andValues values:[Any], withCondition condition:String) -> (Bool,String) {
        if let db = self._dbInstance {
            //creating a statement
            var stmt: OpaquePointer?
            //the insert query
            //let queryString = "INSERT INTO Heroes (name, powerrank) VALUES (?,?)"
            var queryString = "UPDATE \(tableName) SET "
            
            for i in 0 ..< values.count {
                queryString = queryString + "\(columns[i])=?,"
            }
            
            if(condition == ""){
                queryString = (queryString + " ").replacingOccurrences(of: ", ", with: "")
            } else {
                queryString = (queryString + " ").replacingOccurrences(of: ", ", with: "") + " WHERE \(condition)"
            }
            
            
            //preparing the query
            if sqlite3_prepare_v2(db, queryString, -1, &stmt, nil) != SQLITE_OK{
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error preparing update: \(errmsg)")
                return (false,"Error preparing update: \(errmsg)")
            }
            
            //binding the parameters
            for i in 0 ..< values.count {
                //                print( type(of: values[i]))
                if values[i] is String {
                    if sqlite3_bind_text(stmt, Int32(i+1), values[i] as! String, -1, SQLITE_TRANSIENT) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding string: \(errmsg)")
                        return (false,"failure binding string: \(errmsg)")
                    }
                } else if values[i] is Int {
                    if sqlite3_bind_int(stmt, Int32(i+1), Int32(values[i] as! Int)) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding Int: \(errmsg)")
                        return (false,"failure binding Int: \(errmsg)")
                    }
                } else if values[i] is Double {
                    if sqlite3_bind_double(stmt, Int32(i+1), values[i] as! Double) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding Double: \(errmsg)")
                        return (false,"failure binding Double: \(errmsg)")
                    }
                } else if values[i] is Float {
                    if sqlite3_bind_double(stmt, Int32(i+1), Double(values[i] as! Float)) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding Float: \(errmsg)")
                        return (false,"failure binding Float: \(errmsg)")
                    }
                } else if values[i] is Bool {
                    let val = (values[i] as! Bool) == true ? 1 : 0
                    if sqlite3_bind_int(stmt, Int32(i+1), Int32(val)) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding Bool: \(errmsg)")
                        return (false,"failure binding Bool: \(errmsg)")
                    }
                } else if values[i] is Date {
                    if sqlite3_bind_text(stmt, Int32(i+1), (values[i] as! Date).dateToFormattedString(),-1,SQLITE_TRANSIENT) != SQLITE_OK{
                        let errmsg = String(cString: sqlite3_errmsg(db)!)
                        print("failure binding Date: \(errmsg)")
                        return (false,"failure binding Date: \(errmsg)")
                    }
                }
            }
            
            //executing the query to insert values
            if sqlite3_step(stmt) != SQLITE_DONE {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("failure inserting ROW: \(errmsg)")
                stmt = nil
                return (false,"Failure inserting Row: \(errmsg)")
            } else {
                stmt = nil
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// Function that tries to delete rows from an existing table
    ///
    /// - Parameters:
    ///   - tableName: Table where the rows will be deleted
    ///   - condition: Condition to satisfy to delete the rows
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func deleteRowsOnTable(_ tableName:String,withCondition condition:String) -> (Bool,String) {
        if let db = self._dbInstance {
            
            let strQuery = condition == "" ? "DELETE FROM \(tableName)" : "DELETE FROM \(tableName) WHERE \(condition)"
            if sqlite3_exec(db, strQuery , nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error deleting rows: \(errmsg)")
                return (false,"Error deleting rows: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
    
    /// We try to recover a number of rows from the database with a given SQL query. We must send the type of the column we want to recover to be able to get the proper value type
    ///
    /// - Parameters:
    ///   - strQuery: Full SQL query we want to execute
    ///   - types: Types of the columns to recover in order. they can be: String,Int,Double,Float,Bool,Date
    /// - Returns: Returns a tupla containing all the possible records and a Bool that indicates if the query was successful and a string representing an error in case the query was not succesful
    func searchWithQuery(_ strQuery: String, forTypes types:[String]) -> (Dictionary<Int,[Any?]>,Bool,String) {
        var dictValues: Dictionary<Int,[Any?]> = Dictionary<Int,[Any?]>()
        if let db = self._dbInstance {
            var row = 0
            //statement pointer
            var stmt:OpaquePointer?

            //preparing the query
            if sqlite3_prepare_v2(db, strQuery, -1, &stmt, nil) != SQLITE_OK{
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error preparing search \(errmsg)")
                return (dictValues,false,"Error preparing search \(errmsg)")
            }

            //traversing through all the records
            while(sqlite3_step(stmt) == SQLITE_ROW){
                var values: [Any?] = []
                
                for i in 0 ..< types.count {
                    values.append(getColumnValueForSQLStatement(stmt, andColumnNumber: Int32(i), andValueType: types[i]))
                }
                
                dictValues[row] = values
                row = row + 1
            }
            
            if(sqlite3_finalize(stmt) != SQLITE_OK) {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error finalizing prepared statement: \(errmsg)")
                stmt=nil
                return (dictValues,false,"Error finalizing prepared statement: \(errmsg)")
            }
            stmt = nil
            return (dictValues,true,"")
        } else {
            return (dictValues,false,"Database not oppened")
        }
    }
    
    /// Given a pointer to the current Row of a query result, we try to retrieve one of the values of the columns that compose that Row.
    ///
    /// - Parameters:
    ///   - stmt: Pointer to the current Row of the query
    ///   - column: Column number to retrieve from the current Row
    ///   - type: Type of the value to retrieve (String,Int,Double,Float,Bool,Date)
    /// - Returns: Object of the specified type with the value of the column for the Row (or nil if didnt worked)
    fileprivate func getColumnValueForSQLStatement(_ stmt:OpaquePointer?, andColumnNumber column:Int32, andValueType type:String) -> Any? {
        
        switch type.uppercased() {
            case "STRING":
                return String(cString: sqlite3_column_text(stmt, column))
            case "INT":
                return sqlite3_column_int(stmt, column)
            case "INT64":
                return sqlite3_column_int64(stmt, column)
            case "DOUBLE":
                return sqlite3_column_double(stmt, column)
            case "FLOAT":
                return Float(sqlite3_column_int(stmt, column))
            case "BOOL":
                return (sqlite3_column_int(stmt, column) == 1) ? true : false
            case "DATE":
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat =  "yyyy-MM-dd HH:mm:ss.000"
                let date = String(cString: sqlite3_column_text(stmt, column))
                print (date)
                return dateFormatter.date(from:date)
            default:
                return nil
        }
    }
    
    /// We try to add a new column to an already existing Table
    ///
    /// - Parameters:
    ///   - tableName: Table we want to alter
    ///   - column: New column name to add
    ///   - columnType: Type of the data for this new column
    ///   - defaultValue: Default value to put on the existing records
    /// - Returns: Tupla with a Bool (True -> If the operation succeeded, False -> Error occurred) and a String with the error that caused the operation to fail
    func addColumn2ExistingTable(_ tableName:String, columnName column:String, ofType columnType:String, withDefaultValue defaultValue:String) -> (Bool, String) {
        if let db = self._dbInstance {
            
            let strQuery = "ALTER TABLE \(tableName) ADD COLUMN \(column) \(columnType) default \(defaultValue)"
            if sqlite3_exec(db, strQuery , nil, nil, nil) != SQLITE_OK {
                let errmsg = String(cString: sqlite3_errmsg(db)!)
                print("error altering table: \(errmsg)")
                return (false,"Error altering table: \(errmsg)")
            } else {
                return (true,"")
            }
        } else {
            return (false,"Database not oppened")
        }
    }
}


//        _ = SQLiteWrapper.sharedInstance.initWithDBName("Test.sqlite")
//
//
//        //CHECK CREATE TABLE
//        _ = SQLiteWrapper.sharedInstance.createTableWithName("Items4", andColumns: "id INTEGER PRIMARY KEY AUTOINCREMENT, name NVARCHAR(100), age INTEGER, born NVARCHAR(50)")
//
//        //CHECK INSERT ROW
//        let name:String = "PERE"
//        let age = 456
//        let born = Date()
//
//        var objects: [Any] = []
//
//        objects.append(name)
//        objects.append(age)
//        objects.append(born)
//
//        _ = SQLiteWrapper.sharedInstance.insertRowInTable("Items4", withColumnNames: "name,age,born", andValues: objects)
//
//        //CHECK SEARCH FOR ROWS
//        var items: Dictionary<Int,[Any?]>
//        var bSuccess = false
//        var strError = ""
//
//        (items,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT name,age,born FROM Items4", forTypes: ["String","Int","Date"])
//
//        if(bSuccess) {
//            for value in items.values {
//                print(value)
//            }
//        } else {
//            print(strError)
//        }
//
//CHECK CREATE INDEX
//        var success=false
//        (success,_)  =  SQLiteWrapper.sharedInstance.createIndexWithName("idx_Items3_name", onTable: "Items3", andColumn: "name", uniqueValues: false)
//
//        if(success) {
//            print("Indexcreated")
//        }
//
//CHECK TABLE EXISTS
//        var querySucceeded=false
//        var queryResult=false
//        var error=""
//
//        (querySucceeded,queryResult,error) = SQLiteWrapper.sharedInstance.checkTableExists("idx_Items3_name")
//
//        if(querySucceeded) {
//            print(queryResult ? "Exists!" : "DONT Exists")
//        } else {
//            print(error)
//        }

//CHECK DELETE ROWS
//
//        var success = false
//
//        (success,_) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Items4", withCondition: "name LIKE '%PEPE%'")
