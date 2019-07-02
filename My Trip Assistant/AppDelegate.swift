//
//  AppDelegate.swift
//  My Trip Assistant
//
//  Created by Txus C on 23.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import IQKeyboardManagerSwift
import NotificationBannerSwift
import Zip

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        //keyboard manager to avoid hiding text boxes accidentally
        IQKeyboardManager.shared.enable = true
        
        FirebaseConfiguration.shared.setLoggerLevel(FirebaseLoggerLevel.min)
        FirebaseApp.configure()
        //GADMobileAds.configure(withApplicationID: "ca-app-pub-2234749939542398~7208011532")
        //        Add the follow in Info.plist
        //        <key>GADApplicationIdentifier</key>
        //        <string>yourappid</string>
        GADMobileAds.sharedInstance().start(completionHandler: nil)
        
        //To avoid the lag that occurs when showing a keyboard for the first time:
        //
        let textField = UITextField(frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        self.window?.addSubview(textField)
        textField.becomeFirstResponder()
        textField.resignFirstResponder()
        textField.removeFromSuperview()
        
        CheckTables()
        checkNewColumns()
        
        //We create local folders needed to store the pictures from our vehicles/trips
        if(!Tools.checkIfFileExistsAtDocumentsPath("Vehicles"))
        {
            do
            {
                try FileManager.default.createDirectory(at: Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Vehicles"), withIntermediateDirectories: true, attributes: nil)
                
            } catch {
                print("Error creating directory: " + error.localizedDescription)
            }
        }
        if(!Tools.checkIfFileExistsAtDocumentsPath("Trips"))
        {
            do
            {
                try FileManager.default.createDirectory(at: Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Trips"), withIntermediateDirectories: true, attributes: nil)
                
            } catch {
                print("Error creating directory: " + error.localizedDescription)
            }
        }
        if(!Tools.checkIfFileExistsAtDocumentsPath("Expenses"))
        {
            do
            {
                try FileManager.default.createDirectory(at: Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Expenses"), withIntermediateDirectories: true, attributes: nil)
                
            } catch {
                print("Error creating directory: " + error.localizedDescription)
            }
        }
        
        Config.sharedInstance.loadConfig()
        Translations.sharedInstance.loadPrompts()
        
        return true
    }
    
    func CheckTables() {
        var bSuccess = false
        var bResult = false
        var strError = ""
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.initWithDBName("MyTripAssistant.SQLite")
        
        if(bSuccess) {
            //Mirem taula Vehicles
            (bSuccess,bResult,strError) = SQLiteWrapper.sharedInstance.checkTableExists("Vehicles")
            
            if(bSuccess) {
                //La consulta no ha fallat, mirem el resultat
                if(!bResult) {
                    //La taula encara no existeix, la creem
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.createTableWithName("Vehicles", andColumns: "VehicleName nvarchar(250), Odometer Double, AvgeConsumptionSingle Double,AvgeConsumptionX100 Double,ImagePath nvarchar(250),AvgeKMxDeposit Double,AvgeDistancePerLitre Double, DefaultVehicle Int")
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error occurred while creating table Vehicles", subtitle: strError , style: .warning)
                        banner.show()
                    } else {
                        addDefaultVehicles()
                    }
                }
            } else {
                let banner = NotificationBanner(title: "Error occurred while checking DB structure", subtitle: strError , style: .warning)
                banner.show()
            }
            
            //Mirem Taula Trips
            (bSuccess,bResult,strError) = SQLiteWrapper.sharedInstance.checkTableExists("Trips")
            
            if(bSuccess) {
                //La consulta no ha fallat, mirem el resultat
                if(!bResult) {
                    //La taula encara no existeix, la creem
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.createTableWithName("Trips", andColumns: "TripName nvarchar(250), OdometerStart Double, TotalDistance Double, TripDescription nvarchar(500), AvgeConsumptionSingle Double,AvgeConsumptionX100 Double,ImagePath nvarchar(250),AvgeKMxDeposit Double,AvgeDistancePerLitre Double, DefaultTrip Int, VehicleID Int, TotalMoney Double, DateStart nvarchar(50)")
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error occurred while creating table Trips", subtitle: strError , style: .warning)
                        banner.show()
                    }
                }
            } else {
                let banner = NotificationBanner(title: "Error occurred while checking DB structure", subtitle: strError , style: .warning)
                banner.show()
            }
            //Mirem Taula Expenses
            (bSuccess,bResult,strError) = SQLiteWrapper.sharedInstance.checkTableExists("Expenses")
            
            if(bSuccess) {
                //La consulta no ha fallat, mirem el resultat
                if(!bResult) {
                    //La taula encara no existeix, la creem
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.createTableWithName("Expenses", andColumns: "TripID Int, ExpenseType nvarchar(25), ExpenseDescription nvarchar(250), ExpenseDate nvarchar(50), Comments nvarchar(500), ImagePath nvarchar(250), Location1 nvarchar(250), Location2 nvarchar(250), PricexLiter Double, OdometerStart Double, OdometerEnd Double, Value Double, Distance2Ignore Double, CurrencyUsed nvarchar(5)")
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error occurred while creating table Expenses", subtitle: strError , style: .warning)
                        banner.show()
                    } else {
                        //creem un index addicional per TripID
                        (bSuccess,strError) = SQLiteWrapper.sharedInstance.createIndexWithName("TripID_Expenses", onTable: "Expenses", andColumn: "TripID", uniqueValues: false)
                        
                        if(!bSuccess) {
                            let banner = NotificationBanner(title: "Error occurred while creating index TripID on table Expenses", subtitle: strError , style: .warning)
                            banner.show()
                        }
                    }
                }
            } else {
                let banner = NotificationBanner(title: "Error occurred while checking DB structure", subtitle: strError , style: .warning)
                banner.show()
            }        
        } else {
            let banner = NotificationBanner(title: "Error occurred while connecting to Database", subtitle: strError , style: .warning)
            banner.show()
        }
        
    }
    
    func addDefaultVehicles() {
        //Afegim vehicle Avió
        var bSuccess = false
        var objects = [Any]()
        var strError = ""
        
        objects.append("Plane")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(0.0)
        objects.append("DefaultVehiclePlane.jpg")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(true)
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("VEHICLES", withColumnNames: "VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre,DefaultVehicle", andValues: objects)
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while creating default Vehicles", subtitle: strError , style: .warning)
            banner.show()
        }
        //Afegim vehicle Train
        objects.removeAll()
        objects.append("Train")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(0.0)
        objects.append("DefaultVehicleTrain.jpg")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(true)
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("VEHICLES", withColumnNames: "VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre,DefaultVehicle", andValues: objects)
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while creating default Vehicles", subtitle: strError , style: .warning)
            banner.show()
        }
        //Afegim vehicle Ship
        objects.removeAll()
        objects.append("Ship")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(0.0)
        objects.append("DefaultVehicleShip.jpg")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(true)
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("VEHICLES", withColumnNames: "VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre,DefaultVehicle", andValues: objects)
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while creating default Vehicles", subtitle: strError , style: .warning)
            banner.show()
        }
        //Afegim vehicle None
        objects.removeAll()
        objects.append("None")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(0.0)
        objects.append("DefaultVehicleNo.png")
        objects.append(0.0)
        objects.append(0.0)
        objects.append(true)
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("VEHICLES", withColumnNames: "VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre,DefaultVehicle", andValues: objects)
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while creating default Vehicles", subtitle: strError , style: .warning)
            banner.show()
        }
        
        do {
            try Tools.copyResourceFromMainBundleToDocuments(resourceName: "DefaultVehiclePlane.jpg")
            try Tools.copyResourceFromMainBundleToDocuments(resourceName: "DefaultVehicleShip.jpg")
            try Tools.copyResourceFromMainBundleToDocuments(resourceName: "DefaultVehicleTrain.jpg")
            try Tools.copyResourceFromMainBundleToDocuments(resourceName: "DefaultVehicleNo.png")
        } catch let ohno as NSError {
            print(ohno.localizedDescription)
        }
        
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if(url.isFileURL && url.absoluteString.hasSuffix(".MyTrip") && url.absoluteString.contains("TripExpensesData")){
            print ("New airdropFile to process")
            
            var bSuccess=false
            var strError = ""
            let renamedFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData.zip")
            
            (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(renamedFile.lastPathComponent)
            
            if(!bSuccess){
                print(strError)
            }
            
            do{
             _ = try FileManager.default.moveItem(at: url, to: renamedFile)
            } catch let ohno as NSError{
                print(ohno.localizedDescription)
            }
            return true
        } else if(url.isFileURL && url.absoluteString.hasSuffix(".MyTrip") && url.absoluteString.contains("TripFullInfoData") ){
            print ("New airdropFile to process")
            
            var bSuccess=false
            var strError = ""
            let renamedFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData.zip")
            
            (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(renamedFile.lastPathComponent)
            
            if(!bSuccess){
                print(strError)
            }
            
            do{
                _ = try FileManager.default.moveItem(at: url, to: renamedFile)
            } catch let ohno as NSError{
                print(ohno.localizedDescription)
            }
            return true
        }
        return false
    }

    ///En cas que necessitem afegir un nou camp i la DB ja hagi estat creada, afegim els nous valor aquí
    func checkNewColumns() {
        var strError=""
        
        (_,strError) = SQLiteWrapper.sharedInstance.addColumn2ExistingTable("Trips", columnName: "FuelTankLevel", ofType: "Int", withDefaultValue: "1")
        print("Alter table Fueltanklevel result: " + strError)
        
        (_,strError) = SQLiteWrapper.sharedInstance.addColumn2ExistingTable("Trips", columnName: "OdometerEnd", ofType: "Double", withDefaultValue: "0")
        print("Alter table OdometerEnd result: " + strError)
        
    }
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }

    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }


}

