//
//  ADTools.swift
//  Pricing_6140
//
//  Created by Txus Carrion on 18/2/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//  
//  Tools that could be used in any Pathfinder application

import Foundation
import UIKit

class Tools: NSObject
{
    /**
        Function that returns the NSURL corresponding to a NSSearchPathDirectory directory folder
    
        - Parameter directorypath: The NSSearchPathDirectory we want to retrieve the NSURL from
        - Returns: the NSURL corresponding to the NSSearchPathDirectory directory folder
    */
    class func pathURLWithDirectoryType(_ directorypath: FileManager.SearchPathDirectory) -> URL
    {
       return FileManager.default.urls(for: directorypath, in: FileManager.SearchPathDomainMask.userDomainMask).first!
    }
    ///We copy a resource existing on the main bundle of the application to the documents folder
    @objc class func copyResourceFromMainBundleToDocuments(resourceName resource: String) throws
    {
        let filemanager = FileManager.default
        let destinationURL = self.pathURLWithDirectoryType(FileManager.SearchPathDirectory.documentDirectory).appendingPathComponent(resource)
        let originURL = Bundle.main.url(forResource: resource , withExtension: nil)
        
        do
        {
            if(filemanager.fileExists(atPath: destinationURL.path))
            {
                try filemanager.removeItem(at: destinationURL)
            }
            
            try filemanager.copyItem(at: originURL!, to: destinationURL)
        }
        catch let ohno as NSError
        {
            throw ohno
        }
    }
    /**
        Function that given a path and a extension to filter, returns all the contents of this path matching the extension
    
        - Parameters:
            - directoryPath: The NSSearchPathDirectory that we want to search for contents
            - withExtension: The extension of the files we want to retrieve (from all the possible files within the directory)
        - Returns: An [NSURL]? containing all the possible files matching the description
    */
    class func getAllFilesFromDirectory(_ directoryPath: FileManager.SearchPathDirectory, withExtension ext: String) -> [URL]?
    {
        do
        {
            let directoryUrls = try  FileManager.default.contentsOfDirectory(at: self.pathURLWithDirectoryType(directoryPath), includingPropertiesForKeys: nil, options: FileManager.DirectoryEnumerationOptions())
            
            //print("All files in directory:\n\(directoryUrls)")
            
            let filteredFiles = directoryUrls.filter{ $0.pathExtension == ext }
            
            //print("Filtered Files (\(ext)):\n" + filteredFiles.description)
            
            return filteredFiles as [URL]
            
        } catch let error as NSError {
            print(error.localizedDescription)
        }
        
        return nil
    }
    
    ///
    /**
        Given a text file (.txt, .csv), we read all the contents of the file and given a separtor, store each block on an array of strings
    
        - Parameters:
            - filename: The file from which we want to retrieve all the contents
            - andSeparator: the separator we want to use to split the contents of the file
        - Returns: An array of Strings containing all the lines of the text file
    */
    class func arrayFromContentsOfFileWithName(_ filename: URL, andSeparator separator: String) throws -> [String]?
    {
        do
        {
            let content = try String(contentsOfFile: filename.path, encoding: String.Encoding.utf8)
            
            return content.components(separatedBy: separator)
        }
        catch let ohNo as NSError
        {
            print(ohNo.localizedDescription)
            throw ohNo
        }
    }

    /**
     A method to wrap the UIAlertController alert display with a default "ok" button to dismiss the alert.
     This method takes a message string to be displayed on the screen along with a Title for the alert view.
    
     - Parameters:
        - message: The string we want to show on the screen
        - withTitle: The Title we want to give to the Alert Controller
        - viewController: The view where we want the alert to be displayed
    */
    class func alertPopUpWithMessage(_ message: String, withTitle title:String, viewController: UIViewController, andYPosition yPosition: CGFloat)
    {
        let ac = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        
        let okAction = UIAlertAction(title: "Ok", style: .default, handler: nil)
        
        ac.addAction(okAction)
        
        ac.popoverPresentationController?.sourceView=viewController.view
        ac.popoverPresentationController?.sourceRect = CGRect(x: viewController.view.bounds.midX,y: yPosition, width: 0, height: 0)
        ac.popoverPresentationController?.permittedArrowDirections=[]
        viewController.present(ac, animated: true, completion: nil)
    }
    
    /**
     A method to wrap the UIAlertController alert display with a default "ok" button to dismiss the alert.
     It returns to the main view of the Navigation controller after dismissing the dialog
     This method takes a message string to be displayed on the screen along with a Title for the alert view.
     
     - Parameters:
     - message: The string we want to show on the screen
     - withTitle: The Title we want to give to the Alert Controller
     - viewController: The view where we want the alert to be displayed
     */
    class func alertPopUpToMainWithMessage(_ message: String, withTitle title:String, viewController: UIViewController)
    {
        let ac = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        
        let okAction = UIAlertAction(title: "Ok", style: .default, handler: {
            (action) -> Void in
                _ = viewController.navigationController?.popToRootViewController(animated: true)
        })
        
        ac.addAction(okAction)
        viewController.present(ac, animated: true, completion: nil)
    }
    
    ///Given a serial number and a local UDi number for the device, we create the encripted serialnumber for that UDI 
    ///and we compare it to the given Serial to see if they are equal
    class func verifySerialNumber(_ serialNumber: String, withUDI udi: String) -> Bool
    {
        var sikrit = "_XENAIANENAWAPI_"
        var ascii2 = [UInt32?](repeating: nil, count: udi.count)
        var add: UInt32 = 0
        var temp = ""
        
        if (sikrit.count < udi.count)
        {
            sikrit = sikrit.padding(toLength: udi.count, withPad: "_", startingAt: 0)
        }
        
        var indexSikrit2 = sikrit.unicodeScalars.startIndex
        
        for a in udi.unicodeScalars
        {
            add += a.value + sikrit.unicodeScalars[indexSikrit2].value
            
            indexSikrit2 = sikrit.unicodeScalars.index(after: indexSikrit2)
        }
        
        var index2 = udi.unicodeScalars.startIndex
        
        for i in 0 ..< udi.count
        {
            ascii2[i] = (udi.unicodeScalars[index2].value + add) / UInt32(i+1)
            index2 = udi.unicodeScalars.index(after: index2)
            
            temp = temp + "\(ascii2[i]!)"
        }
    
        return serialNumber == temp;
    }
    ///Given a UniqueIdentifierNumber, we generate the Serial associated after encripting the string
    class func generateSerialFromUDI(_ udi: String) -> String
    {
        var sikrit = "_XENAIANENAWAPI_"
        var serial = ""
        var add: UInt32 = 0
        var ascii = [UInt32?](repeating: nil, count: udi.count)
        
        if (sikrit.count < udi.count)
        {
            sikrit = sikrit.padding(toLength: udi.count, withPad: "_", startingAt: 0)
        }
        
        var indexSikrit = sikrit.unicodeScalars.startIndex
        
        for a in udi.unicodeScalars
        {
            add += a.value + sikrit.unicodeScalars[indexSikrit].value
            indexSikrit = sikrit.unicodeScalars.index(after: indexSikrit)
        }
        
        var indexOSNumber = udi.unicodeScalars.startIndex
        
        for i in 0 ..< udi.unicodeScalars.count
        {
            ascii[i] = (udi.unicodeScalars[indexOSNumber].value + add) / UInt32(i+1)
            indexOSNumber = udi.unicodeScalars.index(after: indexOSNumber)
            
            serial += "\(ascii[i]!)"
        }
        
        //print(serial)

        return serial
    }
    ///We create a new OSVerified file with the UDI of the current device (so we register the application)
    class func generateOSVerifiedFile()
    {
        let licenseFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("OSVerified.sys")
        let writeString = Tools.generateSerialFromUDI((UIDevice.current.identifierForVendor?.uuidString)!)+"\r\n"
        
        do
        {
            try writeString.write(to: licenseFile, atomically: false, encoding: String.Encoding.utf8)
            
           // Config.sharedInstance.demoMode = false
         //   Config.sharedInstance.saveConfig()
        }
        catch let ohNo as NSError
        {
            print("Error while saving the OSVerified file: " + ohNo.localizedDescription)
        }

    }
    ///Given a string (supposedly containing true or false), we return the associated boolean
    class func booleanFromString(_ value: String) -> Bool
    {
        return NSString(string: value).boolValue
    }
    
    ///Function that retrieves all the possible IPs of the System
    class func getIFAddresses() -> [String]
    {
        var addresses = [String]()
        
        // Get list of all interfaces on the local machine:
        var ifaddr : UnsafeMutablePointer<ifaddrs>? = nil
        if getifaddrs(&ifaddr) == 0 {
            
            // For each interface ...
            var ptr = ifaddr
            while ptr != nil
            {
                defer { ptr = ptr?.pointee.ifa_next }
                
                let flags = Int32((ptr?.pointee.ifa_flags)!)
                var addr = ptr?.pointee.ifa_addr.pointee
                
                // Check for running IPv4, IPv6 interfaces. Skip the loopback interface.
                if (flags & (IFF_UP|IFF_RUNNING|IFF_LOOPBACK)) == (IFF_UP|IFF_RUNNING)
                {
                    if addr?.sa_family == UInt8(AF_INET) || addr?.sa_family == UInt8(AF_INET6)
                    {
                        // Convert interface address to a human readable string:
                        var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                        if (getnameinfo(&addr!, socklen_t((addr?.sa_len)!), &hostname, socklen_t(hostname.count),nil, socklen_t(0), NI_NUMERICHOST) == 0)
                        {
                            if let address = String.init(validatingUTF8: hostname)
                            {
                                addresses.append(address)
                            }
                        }
                    }
                }
            }
            freeifaddrs(ifaddr)
        }
        
        return addresses
    }       
    
    class func toStringFromUNIT(_ unit:UNITS) -> String {
        switch(unit) {
        case .IMPERIAL:
            return "Imperial"
        case .METRIC:
            return "Metric"
        }
    }
    
    class func toUNITFromString(_ unit:String) -> UNITS {
        switch unit {
        case "Imperial":
            return UNITS.IMPERIAL
        case "Metric":
            return UNITS.METRIC
        default:
            return UNITS.METRIC
        }
    }
    
    // MARK: ***** Local File Functions ******
    ///Mirem si un fitxer existeix al path local
    class func checkIfFileExistsAtDocumentsPath(_ imagePath: String) -> Bool
    {
        var bFileExists = false
        
        if(imagePath.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
            let localURL = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(imagePath)
            
            if FileManager.default.fileExists(atPath: localURL.path)
            {
                bFileExists = true
            }
            else
            {
                bFileExists = false
            }
        }
        
        return bFileExists
    }
    /// Deletes a local files from the app sandbox
    ///
    /// - Parameter path: Path to the file
    /// - Returns: Returns True if succeeded, False otherwise and the error message
    class func deleteFileAtDocumentDirWithName(_ filename:String) -> (Bool,String) {
        if(filename.trimmingCharacters(in: .whitespacesAndNewlines) != "") {
            let fileMan = FileManager.default
            
            let file = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(filename)
            
            if(fileMan.fileExists(atPath: file.path)) {
                do {
                    try fileMan.removeItem(atPath: file.path)
                    return (true,"")
                } catch let ohNo as NSError {
                    print(ohNo.localizedDescription)
                    return (false,ohNo.localizedDescription)
                }
            } else {
                return (false, "File \(filename) not found")
            }
        } else {
            return (true,"")
        }
    }
    
    ///Retornem una imatge existent localment o nil si no s'ha pogut carregar
    class func getLocalImageWithPath(_ imagePath:String) -> UIImage?
    {
        let fileURL = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(imagePath)
        
        do
        {
            let imageData = try Data(contentsOf: fileURL)
            return UIImage(data: imageData)
        } catch {
            print("Error loading image : \(error)")
        }
        return nil
    }
    
    ///Guardem una imatge al disc local i especifiquem un factor de compressió (entre 0.0 i 1.0)
    ///max valuecompression is 1.0 and minimum is 0.0
    ///
    /// - Parameters:
    ///   - pathToImage: pathToImage
    ///   - image: image
    ///   - a_factor: max valuecompression is 1.0 and minimum is 0.0
    ///   - width: si widht = -1, no resize
    class func saveImageToLocalPath(_ pathToImage: String, withImage image:UIImage, andCompressionFactor a_factor:Double, andResizeWithWidth width:Int)
    {
        if(width == -1)
        {
            if let uploadData =  image.jpegData(compressionQuality: CGFloat(a_factor)) //max valuecompression is 1.0 and minimum is 0.0
            {
                //primer guardem la imatge localment, així no l'haurem de tornar a descarregar
                let localURL = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(pathToImage)
                do
                {
                    try uploadData.write(to: localURL)
                } catch {
                    print("Error saving image on local disk: " + error.localizedDescription)
                }
            }
        } else {
            if let uploadData =  image.resizeWithWidth(width: CGFloat(width))!.jpegData(compressionQuality: CGFloat(a_factor)) //max valuecompression is 1.0 and minimum is 0.0
            {
                //primer guardem la imatge localment, així no l'haurem de tornar a descarregar
                let localURL = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(pathToImage)
                do
                {
                    try uploadData.write(to: localURL)
                } catch {
                    print("Error saving image on local disk: " + error.localizedDescription)
                }
            }
        }
        
    }
   
    /// Donada una Date, retornem la string que la representa en format yyyyMMdd (ex. 20180930)
    class func dateToStringyyyyMMdd(_ a_date:Date) -> String
    {
        return "\(a_date.year())" + String(format: "%02d",a_date.month()) + String(format: "%02d",a_date.day())
    }
    /// Donada una string en format yyyyMMdd (ex 20180930), retornem la data equivalent
    class func dateFromStringyyyyMMdd(_ a_strDate:String) -> Date
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat =  "yyyyMMdd"
        
        return dateFormatter.date(from: a_strDate)!
    }
    
    // MARK: ************* MY TRIP ASSISTANT RELATED FUNCTIONS **************
    /// Donat un array que conté tots els camps de un Trip(_rowid_, TripName, OdometerStart, OdometerEnd, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart, FuelTankLevel), el transformem a una struct Trip.
    ///
    /// - Parameters:
    ///   - values: array amb el Trip a decodificar
    /// - Returns: El Trip decodificat
    class func decodeTripFromArray(_ values:[Any?]) -> Trip? {
        
        var decodedTrip: Trip = Trip()
        
        if(values.count != 16){
            return nil
        }
        
        if let value = values[0] as? Int64 {
            //Id
            decodedTrip.ID = Int(value)
        } else {
            return nil
        }
        
        if let value = values[1] as? String {
            //TripName
            decodedTrip.TripName = value
        }
        if let value = values[2] as? Double {
            //OdometerStart
            decodedTrip.OdometerStart = value
        }
        if let value = values[3] as? Double {
            //OdometerEnd
            decodedTrip.OdometerEnd = value
        }
        if let value = values[4] as? Double {
            //TotalDistance
            decodedTrip.TotalDistance = value
        }
        if let value = values[5] as? String {
            //TripDescription
            decodedTrip.TripDescription = value
        }
        if let value = values[6] as? Double {
            //AvgeConsumptionSingle
            decodedTrip.AvgeConsumption = value
        }
        
        if let value = values[7] as? Double {
            //AvgeConsumptionX100
            decodedTrip.AvgeConsumptionx100 = value
        }
        if let value = values[8] as? String {
            //Picture
            decodedTrip.TripImagePath = value
        }
        
        if let value = values[9] as? Double {
            //AvgeKMxDeposit
            decodedTrip.AvgeDistanceRefueling = value
        }
        
        if let value = values[10] as? Double {
            //AvgeDistancePerLitre
            decodedTrip.AvgeDistancePerLitre = value
        }
        
        if let value = values[11] as? Bool {
            //Default trip
            decodedTrip.DefaultTrip = value //== 0 ? false : true
        }
        
        if let value = values[12] as? Int64 {
            //VehicleID
            decodedTrip.VehicleID = Int(value)
        }
        if let value = values[13] as? Double {
            //TotalMoney
            decodedTrip.TotalMoney = value
        }
        if let value = values[14] as? Date {
            //Date start
            decodedTrip.TripStartDate = value
        }
        if let value = values[15] as? Int64 {
            //FuelTankLevel
            decodedTrip.FuelTankLevel = Int(value)
        }
        
        return decodedTrip
    }
    /// Donat un array que conté tots els camps de una Despesa(_row_id, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore), el transformem a una struct Expense.
    ///
    /// - Parameters:
    ///   - values: array amb la Despesa a decodificar
    /// - Returns: La Despesa decodificada
    class func decodeExpenseFromArray(_ values:[Any?]) -> Expense? {
        
        var decodedExpense: Expense = Expense()
        
        if(values.count != 15){
            return nil
        }
        
        if let value = values[0] as? Int64 {
            //Id
            decodedExpense.ID = Int(value)
        } else {
            return nil
        }
        
        if let value = values[1] as? Int64 {
            //TripID
            decodedExpense.TripID = Int(value)
        }
        if let value = values[2] as? String {
            //ExpenseType
            decodedExpense.ExpenseType = Tools.toExpenseTypeFromString(value)
        }
        if let value = values[3] as? String {
            //ExpenseDescription
            decodedExpense.ExpenseDescription = value
        }
        if let value = values[4] as? Date {
            //ExpenseDate
            decodedExpense.ExpenseDate = value
        }
        if let value = values[5] as? String {
            //Comments
            decodedExpense.Comments = value
        }
        
        if let value = values[6] as? String {
            //ImagePath
            decodedExpense.ExpenseImagePath = value
        }
        if let value = values[7] as? String {
            //Location1
            decodedExpense.Location1 = value
        }
        
        if let value = values[8] as? String {
            //Location2
            decodedExpense.Location2 = value
        }
        
        if let value = values[9] as? Double {
            //PricexLiter
            decodedExpense.PricexLiter = value
        }
        
        if let value = values[10] as? Double {
            //OdometerStart
            decodedExpense.OdometerStart = value
        }
        
        if let value = values[11] as? Double {
            //OdometerEnd
            decodedExpense.OdometerEnd = value
        }
        
        if let value = values[12] as? Double {
            //Value
            decodedExpense.ExpenseValue = value
        }
        if let value = values[13] as? Double {
            //Distance2Ignore
            decodedExpense.Distance2Ignore = value
        }
        if let value = values[14] as? String {
            //Location2
            decodedExpense.CurrencyUsed = value
        }
        
        
        return decodedExpense
    }
    
    /// Donat un array que conté tots els camps de un Vehicle (_rowid_,VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre, DefaultVehicle FROM VEHICLES ORDER BY DefaultVehicle), el transformem a una struct Vehicle.
    ///
    /// - Parameters:
    ///   - values: array amb el Vehicle a extreure
    /// - Returns: El Vehicle decodificat
    class func decodeVehicleFromArray(_ values:[Any?]) -> Vehicle? {
        var vehicle = Vehicle()
        
        if(values.count != 9) {
            return nil
        }
        
        if let value = values[0] as? Int64 {
            //Id
            vehicle.ID = Int(value)
        } else {
            return nil
        }
        
        if let value = values[1] as? String {
            //VehicleName
            vehicle.VehicleName = value
        }
        if let value = values[2] as? Double {
            //Odometer
            vehicle.Odometer = value
        }
        
        if let value = values[3] as? Double {
            //AvgeConsumptionSingle
            vehicle.AvgeConsumption = value
        }
        
        if let value = values[4] as? Double {
            //AvgeConsumptionX100
            vehicle.AvgeConsumptionx100 = value
        }
        if let value = values[5] as? String {
            //Picture
            vehicle.VehicleImagePath = value
        }
        
        if let value = values[6] as? Double {
            //AvgeKMxDeposit
            vehicle.AvgeDistanceRefueling = value
        }
        
        if let value = values[7] as? Double {
            //AvgeDistancePerLitre
            vehicle.AvgeDistancePerLitre = value
        }
        
        if let value = values[8] as? Int32 {
            //Default vehicle
            vehicle.DefaultVehicle = value == 0 ? false : true
        }
        
        return vehicle
    }
    
    /// Probem a cercar a la base de dades a la taula de vehicles per un Vehicle amb el ID donat
    ///
    /// - Parameter id: ID del Vehicle a cercar
    /// - Returns: Vehicle trobat o nil si no existia
    class func getVehicleWithID(_ id: Int) -> Vehicle? {
        var bSuccess = false
        var dictVehicles = Dictionary<Int,[Any?]>()
        
        (dictVehicles, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_,VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre, DefaultVehicle FROM VEHICLES WHERE _rowid_=\(id)", forTypes: ["Int64","String","Double","Double","Double","String","Double","Double","Bool"])
        
        if(!bSuccess) {
           return nil
        } else {
            if(dictVehicles.values.count > 0) {
                return Tools.decodeVehicleFromArray(dictVehicles[0]!)
            } else {
                return nil
            }
        }
    }
    /// Probem a cercar a la base de dades a la taula de Trips per un Trip amb el ID donat
    ///
    /// - Parameter id: ID del Vehicle a cercar
    /// - Returns: Trip trobat o nil si no existia
    class func getTripWithID(_ id: Int) -> Trip? {
        var bSuccess = false
        var dictTrip = Dictionary<Int,[Any?]>()
        
        (dictTrip, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, OdometerEnd, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart, FuelTankLevel FROM Trips WHERE _rowid_=\(id)", forTypes: ["Int64","String","Double","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date","Int"])
        
        if(!bSuccess) {
            return nil
        } else {
            if(dictTrip.values.count > 0) {
                return Tools.decodeTripFromArray(dictTrip[0]!)
            } else {
                return nil
            }
        }
    }
    /// Recuperem totes les despeses d'un Viatge
    ///
    /// - Parameter id: ID del Viatge del qual recuperar les despeses
    /// - Returns: Tupla amb el resultat de la funció (True -> no hi ha hagut cap error, Array de despeses del Viatge, String amb el possible error en cas de que n'hi hagi hagut algun)
    class func getExpensesForTripWithID(_ id: Int) -> (Bool,[Expense],String) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        var expenses = [Expense]()
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore, CurrencyUsed FROM Expenses WHERE TripID = \(id) ORDER BY ExpenseDate ASC", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double","String"])
        
        if(!bSuccess) {
            //Error occurred while retrieving Expenses
            print("Error recuperant despeses: " + strError)
            expenses.removeAll()
            return (false,expenses,strError)
        } else {
            for rawExpense in dictExpenses.values {
                if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                    expenses.append(expense)
                }
            }
        }
        
        return (true,expenses,"")
    }
    
    /// Recuperem les diferent dates de les despeses d'un Viatge (ignorem la hora)
    ///
    /// - Parameter id: ID del Viatge del qual recuperar les dates
    /// - Returns: Tupla amb el resultat de la funció (True -> no hi ha hagut cap error, Array de despeses del Viatge, String amb el possible error en cas de que n'hi hagi hagut algun)
    class func getDatesForExpensesForTripWithID(_ id: Int) -> (Bool,[Date],String) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        var dates = [Date]()
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT DISTINCT SUBSTR(ExpenseDate,0,10) FROM Expenses WHERE TripID = \(id) ORDER BY ExpenseDate ASC", forTypes: ["String"])
        
        if(!bSuccess) {
            //Error occurred while retrieving Expenses
            print("Error recuperant despeses: " + strError)
            dates.removeAll()
            return (false,dates,strError)
        } else {
            let date = Date()
            for rawExpense in dictExpenses.values {
                for value in rawExpense {
                    if let val = value as? String {                                                
                        if let dat = date.fromCompos2(date: val){
                            dates.append(dat)
                        }
                    }
                }
            }
        }
        
        return (true,dates.sorted(),"")
    }
    
    /// Recuperem les diferent despeses per un viatge i una data concreta (ignorem la hora)
    ///
    /// - Parameter id: ID del Viatge del qual recuperar les dates
    /// - Returns: Tupla amb el resultat de la funció (True -> no hi ha hagut cap error, Array de despeses del Viatge, String amb el possible error en cas de que n'hi hagi hagut algun)
    class func getExpensesForTripWithID(_ id: Int, andDate date:String) -> (Bool,[Expense],String) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        var expenses = [Expense]()
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore, CurrencyUsed FROM Expenses WHERE TripID = \(id) AND ExpenseDate LIKE '\(date)%' ORDER BY ExpenseDate ASC", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double","String"])
        
        if(!bSuccess) {
            //Error occurred while retrieving Expenses
            print("Error recuperant despeses: " + strError)
            expenses.removeAll()
            return (false,expenses,strError)
        } else {
            for rawExpense in dictExpenses.values {
                if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                    expenses.append(expense)
                }
            }
        }
        
        return (true,expenses,"")
    }
    
    
    /// Retornem el ID de l'ultim viatge introduït a la BBDD
    ///
    /// - Parameter id: ID del Vehicle a cercar
    /// - Returns: Vehicle trobat o nil si no existia
    class func getLastTripID() -> Int {
        var bSuccess = false
        var dictTrips = Dictionary<Int,[Any?]>()
        
        (dictTrips, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_ FROM Trips ORDER BY _rowid_ DESC LIMIT 1", forTypes: ["Int64"])
        
        if(!bSuccess) {
            return 0
        } else {
            if(dictTrips.values.count ==  1) {
                return Int(dictTrips[0]![0] as! Int64)
            } else {
                return 0
            }
        }
    }
    
    /// Retornem un string que representa un valor del enum EXPENSE_TYPE
    ///
    /// - Parameter expense: Valor que volem transformar a string
    /// - Returns: Expense_Type transformat a string
    class func toStringFromExpenseType(_ expense:EXPENSE_TYPE) -> String {
        switch expense {
        case .ACCOMODATION:
            return "ACCOMODATION"
        case .FOOD:
            return "FOOD"
        case .OTHERS:
            return "OTHERS"
        case .PETROL:
            return "PETROL"
        case .TOLLS:
            return "TOLLS"
        case .TRANSPORT:
            return "TRANSPORT"
        }
    }
    
    /// Retornem un string que representa un valor del enum EXPENSE_TYPE
    ///
    /// - Parameter expense: Valor que volem transformar a string
    /// - Returns: Expense_Type transformat a string
    class func toStringLocalizedFromExpenseType(_ expense:EXPENSE_TYPE) -> String {
        
        switch expense {
        case .ACCOMODATION:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation").capitalized
        case .FOOD:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food").capitalized
        case .OTHERS:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others").capitalized
        case .PETROL:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol").capitalized
        case .TOLLS:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls").capitalized
        case .TRANSPORT:
            return Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport").capitalized
        }
    }
    
    /// Retornem un enum de ExPENSE_TYPE a partir del string pasat com a paràmetre
    ///
    /// - Parameter expense: Cadena que representa un EXPENSE_TYPE
    /// - Returns: Valor EXPENSE_TYPE resultant de parsejar el string passat com a paràmetre. En cas de no reconeixer l'string retornem OTHER
    class func toExpenseTypeFromString(_ expense:String) -> EXPENSE_TYPE {
        switch expense.uppercased() {
        case "ACCOMODATION","ALLOTJAMENT","ALOJAMIENTO","UNTERKUNFT":
            return .ACCOMODATION
        case "FOOD","MENJAR","COMIDA","ESSEN":
            return .FOOD
        case "OTHERS","ALTRES","OTROS","ANDERE":
            return .OTHERS
        case "PETROL","GASOLINA","BENZINA","BENZIN","GASOLINE":
            return .PETROL
        case "TOLLS","PEATJES","PEAJES","MAUT":
            return .TOLLS
        case "TRANSPORT","TRANSPORTE":
            return .TRANSPORT
        default:
            return.OTHERS
        }
    }
    
    ///Function that translates from the enum LANGUAGE to the belonging string
    class func toStringFromLanguage(Language lang:LANGUAGE) -> String
    {
        switch lang {
        case .CATALAN:
            return "Catalan"
        case .SPANISH:
            return "Spanish"
        case .ENGLISH:
            return "English"
        case .GERMAN:
            return "German"
        case .ANY:
            return "ANY"
        }
    }
    ///Function that translates from a string representing a LANGUAGE to the corresponding enum value
    class func toLanguageFromString(Language lang:String) -> LANGUAGE
    {
        switch lang
        {
        case "Catalan":
            return LANGUAGE.CATALAN
        case "Català":
            return LANGUAGE.CATALAN
        case "Catalán":
            return LANGUAGE.CATALAN
        case "Catalanisch":
            return LANGUAGE.CATALAN
        case "Spanish":
            return LANGUAGE.SPANISH
        case "Español":
            return LANGUAGE.SPANISH
        case "Espanyol":
            return LANGUAGE.SPANISH
        case "Spanisch":
            return LANGUAGE.SPANISH
        case "English":
            return LANGUAGE.ENGLISH
        case "Inglés":
            return LANGUAGE.ENGLISH
        case "Anglès":
            return LANGUAGE.ENGLISH
        case "Englisch":
            return LANGUAGE.ENGLISH
        case "German":
            return LANGUAGE.GERMAN
        case "Alemán":
            return LANGUAGE.GERMAN
        case "Alemany":
            return LANGUAGE.GERMAN
        case "Deutsch":
            return LANGUAGE.GERMAN
        case "ANY":
            return LANGUAGE.ANY
        default:
            return LANGUAGE.ANY
        }
    }
    class func sorterForExpenseByDateDesc(this:Expense, that:Expense) -> Bool
    {
        return this.ExpenseDate > that.ExpenseDate
    }
    class func sorterForExpenseByDateAsc(this:Expense, that:Expense) -> Bool
    {
        return this.ExpenseDate < that.ExpenseDate 
    }
    
    /// Retornem un string que conté totes les possibles monedes utilitzades per un determinat trip y ExpenseType separat per "/". Per exemple €/$
    ///
    /// - Parameters:
    ///   - tripID: Id del Viatge del qual buscarem les differents Monedes
    ///   - expenseType: Tipus de despesa de la qual cercar les differents monedes
    /// - Returns: String amb les monedes utilitzades
    class func getCurrencySymbolsUsedForTrip(tripID:Int, andExpenseType expenseType:EXPENSE_TYPE) -> String {
        var bSuccess = false
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        (dictExpenses, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT Distinct(CurrencyUsed) FROM Expenses WHERE TripID = \(tripID) AND ExpenseType = '\(Tools.toStringFromExpenseType(expenseType))'", forTypes: ["String"])
        
        if(bSuccess) {
            if(dictExpenses.values.count == 1) {
                return dictExpenses[0]![0] as! String
            }
            var strCurrencys = ""
            for rawExpense in dictExpenses.values {
                strCurrencys = strCurrencys + (rawExpense[0]! as! String) + "/"
            }
            if(strCurrencys.count > 0) {
                return strCurrencys.subStringFromStartPosition(0, lenght: strCurrencys.count-1)
            }
        }
        return Config.sharedInstance.currencySymbol
    }
    
    /// Retornem un string que conté totes les possibles monedes utilitzades per un determinat trip y data (ignorant la hora) separat per "/". Per exemple €/$
    ///
    /// - Parameters:
    ///   - tripID: Id del Viatge del qual buscarem les differents Monedes
    ///   - date: Data de les despeses de les quals cercar les differents monedes (forma yyyy-MM-dd)
    /// - Returns: String amb les monedes utilitzades
    class func getCurrencySymbolsUsedForTrip(tripID:Int, andDate date:String) -> String {
        var bSuccess = false
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        (dictExpenses, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT Distinct(CurrencyUsed) FROM Expenses WHERE TripID = \(tripID) AND ExpenseDate LIKE '\(date)%'", forTypes: ["String"])
        
        if(bSuccess) {
            if(dictExpenses.values.count == 1) {
                return dictExpenses[0]![0] as! String
            }
            var strCurrencys = ""
            for rawExpense in dictExpenses.values {
                strCurrencys = strCurrencys + (rawExpense[0]! as! String) + "/"
            }
            if(strCurrencys.count > 0) {
                return strCurrencys.subStringFromStartPosition(0, lenght: strCurrencys.count-1)
            }
        }
        return Config.sharedInstance.currencySymbol
    }
    
    /// Retornem un string que conté totes les possibles monedes utilitzades per un determinat trip separat per "/". Per exemple €/$
    ///
    /// - Parameters:
    ///   - tripID: Id del Viatge del qual buscarem les differents Monedes
    /// - Returns: String amb les monedes utilitzades
    class func getCurrencySymbolsUsedForTrip(tripID:Int) -> String {
        var bSuccess = false
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        (dictExpenses, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT Distinct(CurrencyUsed) FROM Expenses WHERE TripID = \(tripID)", forTypes: ["String"])
        
        if(bSuccess) {
            if(dictExpenses.values.count == 1) {
                return dictExpenses[0]![0] as! String
            }
            var strCurrencys = ""
            for rawExpense in dictExpenses.values {
                strCurrencys = strCurrencys + (rawExpense[0]! as! String) + "/"
            }
            if(strCurrencys.count > 0) {
                return strCurrencys.subStringFromStartPosition(0, lenght: strCurrencys.count-1)
            }
        }
        return Config.sharedInstance.currencySymbol
    }
    
    /// Mirem si ja tenim un viatge amb el nom pasat com a paràmetre
    ///
    /// - Parameters:
    ///   - tripName: Nom del Viatge del qual volem mirar si existeix
    /// - Returns: Trip does not exist (-1), Trip exists (0 or >)
    class func tripExistWithName(_ tripName:String) -> Int {
        var bSuccess = false
        var dictExpenses = Dictionary<Int,[Any?]>()
        
        (dictExpenses, bSuccess,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_ FROM Trips WHERE TripName = '\(tripName)'", forTypes: ["Int64"])
        
        if(bSuccess) {
            if(dictExpenses.values.count > 0) {
                for values in dictExpenses.values{
                    if let id = values[0] as? Int64 {
                        return Int(id)
                    }
                    break
                }
                return -1
            }
        }
        return -1
    }
}
