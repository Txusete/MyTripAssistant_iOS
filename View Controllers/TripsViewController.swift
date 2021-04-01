//
//  VehiclesViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 29.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift
import Zip

class TripsViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    var _dictTrips = Dictionary<Int,[Any?]>()
    var _iTripID2ImportExpenses = -1
    var _bSelectTrip2ImportExpenses = false
    var _bSelectTrip2CombineExpenses = false
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var tableTrips: UITableView!
    @IBOutlet var buttonAdd: UIButton!
    @IBOutlet var buttonDelete: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        tableTrips.delegate = self
        tableTrips.dataSource = self
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        loadPrompts()
        loadTrips()
        tableTrips.reloadData()
        
        if(_iTripID2ImportExpenses != -1){
            //estem retornant de crear un trip per importar despeses copiades per airdrop
            importExpensesIntoTripID(_iTripID2ImportExpenses,andIsFullTrip: false)
        } else {
            checkImportedExpenses()
        }
    }
    
    @IBAction func buttonAddTrip_Clicked(_ sender: Any) {
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneNewTrip") as! AddTripViewController
        
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func buttonDelete_Clicked(_ sender: Any) {
        toggleEditing()
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("MainMenuTableViewController_my trips")
        self.buttonAdd.setTitle(Translations.sharedInstance.getPrompt4Key("General_Add"), for: UIControl.State.normal)
        self.buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Delete"), for: UIControl.State.normal)        
        
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/3646851108"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    func checkImportedExpenses(){
        
        let tripExpensesDataDirectory = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData")
        
        let tripExpensesDataFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData.zip")
        
        let tripFullInfoDataDirectory = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData")
        let tripFullInfoDataFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData.zip")
        
        _ = Tools.deleteFileAtDocumentDirWithName(tripExpensesDataDirectory.lastPathComponent)
        _ = Tools.deleteFileAtDocumentDirWithName(tripFullInfoDataDirectory.lastPathComponent)
        
        if(FileManager.default.fileExists(atPath: tripExpensesDataFile.path)){
            //hem trobat informació de despeses importades, preguntem si les volem importar a un viatge nou, a un d'existent o esborrar-les
            //Despeses per importar - S'ha trobat un fitxer de despeses per importar al sistema, que desitja fer?
            let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_questionExpenseToImport"), message:  Translations.sharedInstance.getPrompt4Key("MyTripsViewController_questionExpenseToImportDetail"), preferredStyle: .actionSheet)
            
            //Importar a un nuevo viaje
            let newTrip = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_import2NewTrip"), style: .default, handler: { (alert) in
                
                self.unpackExportedExpensesFile(tripExpensesDataFile)
                
                let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                let vc = storyBoard.instantiateViewController(withIdentifier: "sceneNewTrip") as! AddTripViewController
                vc._bTrip4ExportedExpenses = true
                vc._vcTrips = self
                let backItem = UIBarButtonItem()
                backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
                self.navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
                self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
                self.navigationController?.pushViewController(vc, animated: true)
            })
            //Importar a un viaje existente
            let existingTrip = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_import2ExistingTrip"), style: .default, handler: { (alert) in
                
                self.unpackExportedExpensesFile(tripExpensesDataFile)
                self._bSelectTrip2ImportExpenses = true
                //Seleccionar Viaje al que importar los gastos
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_selectTrip2ImportExpenses") , style: .info)
                banner.show()
                
            })
            //Borrar archivo
            let deleteFile = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_deleteExpensesFile"), style: .destructive, handler: { (alert) in
                
                var bsuccess=false
                var strError=""
                
                (bsuccess,strError) = Tools.deleteFileAtDocumentDirWithName(tripExpensesDataFile.lastPathComponent)
                if(bsuccess){
                    //File deleted
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_fileDeleted"),  style: .info)
                    banner.show()
                } else {
                    //Error deleting file
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorfileDeleted"), subtitle: strError, style: .danger)
                    banner.show()
                }                
            })
            
            //Cancelar
            let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
                
            }
            
            ac.addAction(newTrip)
            ac.addAction(existingTrip)
            ac.addAction(deleteFile)
            ac.addAction(cancel)
            
            ac.popoverPresentationController?.sourceView=self.view
            ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
            ac.popoverPresentationController?.permittedArrowDirections=[]
            
            self.present(ac, animated: true, completion: nil)
        }
        
        ///FULL TRIP TO IMPORT
        
        if(FileManager.default.fileExists(atPath: tripFullInfoDataFile.path)){
            //hem trobat informació de un full viatge, creem un viatge nou i importem les despeses
            //Despeses per importar - S'ha trobat un fitxer de despeses exportades d'un viatge complert, que desitja fer?
            let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_questionExpenseToImport"), message:  Translations.sharedInstance.getPrompt4Key("MyTripsViewController_questionExpenseToImportFullTripDetail"), preferredStyle: .actionSheet)
            
            //Importar
            let newTrip = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_importTrip"), style: .default, handler: { (alert) in
                
                self.unpackExportedExpensesFile(tripFullInfoDataFile)
                let tripID = self.createTripFromInfoFile()
                
                if(tripID != -1) {
                    self.importExpensesIntoTripID(tripID,andIsFullTrip: true)
                }
                
            })
            //Combinar viatge
            let combinedTrip = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_mergeTrip"), style: .default, handler: { (alert) in
                
                self.unpackExportedExpensesFile(tripFullInfoDataFile)
                
                self._bSelectTrip2CombineExpenses = true
                //Seleccionar Viaje al que importar los gastos
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_selectTrip2ImportExpenses") , style: .info)
                banner.show()
                
            })
            //Borrar archivo
            let deleteFile = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_deleteExpensesFile"), style: .destructive, handler: { (alert) in
                
                var bsuccess=false
                var strError=""
                
                (bsuccess,strError) = Tools.deleteFileAtDocumentDirWithName(tripFullInfoDataFile.lastPathComponent)
                if(bsuccess){
                    //File deleted
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_fileDeleted"),  style: .info)
                    banner.show()
                } else {
                    //Error deleting file
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorfileDeleted"), subtitle: strError, style: .danger)
                    banner.show()
                }
            })
            
            //Cancelar
            let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
                
            }
            
            ac.addAction(newTrip)
            ac.addAction(combinedTrip)
            ac.addAction(deleteFile)
            ac.addAction(cancel)
            
            ac.popoverPresentationController?.sourceView=self.view
            ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
            ac.popoverPresentationController?.permittedArrowDirections=[]
            
            self.present(ac, animated: true, completion: nil)
        }
    }
    
    func unpackExportedExpensesFile(_ filename:URL) {
        do{
            if(FileManager.default.fileExists(atPath: filename.path)){
                _ = try Zip.quickUnzipFile(filename)
            }
        } catch let ohno as NSError{
            //Error unzipping expenses
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorUnzipping"), subtitle: ohno.localizedDescription , style: .danger)
            banner.show()
        }
    }
    
    func importExpensesIntoTripID(_ tripID:Int, andIsFullTrip bFullTrip:Bool) {
        var dataFile: URL
        var expenses = [Expense]()
        var bFound = false
        
        if(bFullTrip){
            dataFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData/TripExpensesSummary.csv")
        } else {
            dataFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData/TripExpensesSummary.csv")
        }
        
        if(self._bSelectTrip2CombineExpenses) {
            //cerquem les despeses ja existents al trip seleccionat
            (_,expenses,_) = Tools.getExpensesForTripWithID(tripID)
        }
        
        if(FileManager.default.fileExists(atPath: dataFile.path)) {
            do{
                if let rows = try Tools.arrayFromContentsOfFileWithName(dataFile, andSeparator: "\n"){
                    for row in rows {
                        let rawData = row.components(separatedBy: "\t")
                        if(rawData.count == 13) {
                            var expense = Expense()
                            let newImageName = "Expenses/\(rawData[1])\(Date().day())\(Date().hour())\(Date().minute())\(Date().second()).jpg"
                            
                            expense.TripID = tripID
                            expense.ExpenseType = Tools.toExpenseTypeFromString(rawData[0])
                            expense.ExpenseDescription = rawData[1]
                            expense.ExpenseDate = Date().fromCompos(date: rawData[2])!
                            expense.Comments = rawData[3]
                            expense.ExpenseImagePath = newImageName //rawData[4]
                            expense.Location1 = rawData[5]
                            expense.Location2 = rawData[6]
                            expense.PricexLiter =  Double(rawData[7].replacingOccurrences(of: ",", with: ".").numbers != "" ? rawData[7].replacingOccurrences(of: ",", with: ".").numbers : "0")!
                            expense.OdometerStart = Double(rawData[8].replacingOccurrences(of: ",", with: ".").numbers != "" ? rawData[8].replacingOccurrences(of: ",", with: ".").numbers : "0")!
                            expense.OdometerEnd = Double(rawData[9].replacingOccurrences(of: ",", with: ".").numbers != "" ? rawData[9].replacingOccurrences(of: ",", with: ".").numbers : "0")!
                            expense.ExpenseValue = Double(rawData[10].replacingOccurrences(of: ",", with: ".").numbers != "" ? rawData[10].replacingOccurrences(of: ",", with: ".").numbers : "0")!
                            expense.Distance2Ignore = Double(rawData[11].replacingOccurrences(of: ",", with: ".").numbers != "" ? rawData[11].replacingOccurrences(of: ",", with: ".").numbers : "0")!
                            expense.CurrencyUsed = rawData[12]
                            
                            bFound = false
                            if(self._bSelectTrip2CombineExpenses) {
                                for expense2 in expenses {
                                    if(expense2.ExpenseType == expense.ExpenseType && expense2.ExpenseDate.toShortDateString() == expense.ExpenseDate.toShortDateString() && expense2.ExpenseValue == expense.ExpenseValue && expense2.ExpenseDescription == expense.ExpenseDescription){
                                        bFound = true
                                        break
                                    }
                                }
                            }
                            
                            //Afegim la expense a la BBDD
                            if(!bFound) {
                                var objects = [Any]()
                                var strError = ""
                                var bSuccess = false
                                
                                objects.append(expense.TripID)
                                objects.append(Tools.toStringFromExpenseType(expense.ExpenseType))
                                objects.append(expense.ExpenseDescription)
                                objects.append(expense.ExpenseDate)
                                objects.append(expense.Comments)
                                objects.append(expense.ExpenseImagePath)
                                objects.append(expense.Location1)
                                objects.append(expense.Location2)
                                objects.append(expense.PricexLiter)
                                objects.append(expense.OdometerStart)
                                objects.append(expense.OdometerEnd)
                                objects.append(expense.ExpenseValue)
                                objects.append(expense.Distance2Ignore)
                                objects.append(expense.CurrencyUsed)
                                
                                (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("Expenses", withColumnNames: "TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore,CurrencyUsed", andValues: objects)
                                
                                if(!bSuccess) {
                                    //Error inserting row on Expenses table
                                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorInsertingRow"), subtitle: strError , style: .danger)
                                    banner.show()
                                } else {
                                    var originImageUrl: URL
                                    
                                     if(bFullTrip){
                                        originImageUrl = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData/" + rawData[4].replacingOccurrences(of: "Expenses/", with: ""))
                                     } else {
                                        originImageUrl = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData/" + rawData[4].replacingOccurrences(of: "Expenses/", with: ""))
                                    }
                                    
                                    let destinationImageUrl = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(newImageName)
                                    
                                    if(FileManager.default.fileExists(atPath: originImageUrl.path)) {
                                        do{
                                            try FileManager.default.moveItem(at: originImageUrl, to: destinationImageUrl)
                                        } catch let ohno as NSError{
                                            print("error moving image file to expenses. \(ohno.localizedDescription)")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyBoard.instantiateViewController(withIdentifier: "sceneCurrentTrip") as! CurrentTripViewController
                    
                    vc._currentTrip = Tools.getTripWithID(tripID)
                    let backItem = UIBarButtonItem()
                    backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
                    self.navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
                    self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            } catch let ohno as NSError{
                //Error processing expenses data file
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorProcesingExpensesFile"), subtitle: ohno.localizedDescription , style: .danger)
                banner.show()
            }
            
            self._bSelectTrip2CombineExpenses = false
            
            loadTrips()
            tableTrips.reloadData()
            _ = Tools.deleteFileAtDocumentDirWithName(dataFile.lastPathComponent)
            if(bFullTrip){
                _ = Tools.deleteFileAtDocumentDirWithName(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData.zip").lastPathComponent)
            }else{
                _ = Tools.deleteFileAtDocumentDirWithName(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData.zip").lastPathComponent)
            }
        }
        _iTripID2ImportExpenses = -1
    }
    
    func createTripFromInfoFile() -> Int {
        let dataFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData/TripGeneralInfo.txt")
        if(FileManager.default.fileExists(atPath: dataFile.path)) {
            do{
                if let rows = try Tools.arrayFromContentsOfFileWithName(dataFile, andSeparator: "\n"){
                    var tripID = -1
                    var trip = Trip()
                    trip.VehicleID = 0
                    trip.DefaultTrip = false
                    trip.FuelTankLevel = 3
                    
                    for row in rows {
                        let rawData = row.components(separatedBy: " = ")
                        if(rawData.count > 0) {
                            switch(rawData[0].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines) ){
                            case "Name":
                                tripID = Tools.tripExistWithName(rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines))
                                if(tripID != -1) {
                                    trip.TripName = rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines) + " " + Date().today2StringNoTime()
                                } else {
                                    trip.TripName = rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
                                }
                            case "Description":
                                trip.TripDescription = rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
                            case "Start Date":
                                trip.TripStartDate = Date().fromCompos(date: rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines))!
                            case "Odometer Start":
                                trip.OdometerStart = Double(rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)) ?? 0
                            case "Odometer End":
                                trip.OdometerEnd = Double(rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)) ?? 0
                            case "Image Name":
                                trip.TripImagePath = rawData[1].trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
                            default: break
                            }
                        }
                    }

                    var objects = [Any]()
                    var strError = ""
                    var bSuccess = false
                    
                    objects.append(trip.TripName)
                    objects.append(trip.OdometerStart)
                    objects.append(trip.OdometerEnd)
                    objects.append(trip.TotalDistance)
                    objects.append(trip.TripDescription)
                    objects.append(trip.AvgeConsumption)
                    objects.append(trip.AvgeConsumptionx100)
                    objects.append(trip.TripImagePath)
                    objects.append(trip.AvgeDistanceRefueling)
                    objects.append(trip.AvgeDistancePerLitre)
                    objects.append(trip.DefaultTrip)
                    objects.append(trip.VehicleID)
                    objects.append(trip.TotalMoney)
                    objects.append(trip.TripStartDate)
                    objects.append(trip.FuelTankLevel)
                    
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("Trips", withColumnNames: "TripName, OdometerStart, OdometerEnd, TotalDistance, TripDescription, AvgeConsumptionSingle, AvgeConsumptionX100, ImagePath, AvgeKMxDeposit, AvgeDistancePerLitre, DefaultTrip, VehicleID, TotalMoney, DateStart, FuelTankLevel", andValues: objects)
                    
                    if(!bSuccess) {
                        Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_errorsavingtrip")) \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                    }
                    
                    //copiem la imatge del trip
                    let originImageUrl = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData/" + trip.TripImagePath.replacingOccurrences(of: "Trips/", with: ""))
                    let destinationImageUrl = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(trip.TripImagePath)
                    
                    if(FileManager.default.fileExists(atPath: originImageUrl.path)) {
                        do{
                            try FileManager.default.moveItem(at: originImageUrl, to: destinationImageUrl)
                        } catch let ohno as NSError{
                            print("error moving image file to Trips. \(ohno.localizedDescription)")
                        }
                    }
                    
                    return Tools.tripExistWithName(trip.TripName)
                }
            }  catch let ohno as NSError{
                //Error processing expenses data file
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_errorProcesingExpensesFile"), subtitle: ohno.localizedDescription , style: .danger)
                banner.show()
            }
        }
        
        return -1
    }
    
    @objc private func toggleEditing()
    {
        tableTrips.setEditing(!tableTrips.isEditing, animated: true) // Set opposite value of current editing status
        if(tableTrips.isEditing)
        {
            //Hecho
            buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Done"), for: UIControl.State.normal)
        }
        else
        {
            //Borrar
            buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Delete"), for: UIControl.State.normal)
        }
    }
    
    func loadTrips() {
        var bSuccess = false
        var strError = ""
        _dictTrips.removeAll()
        
        (_dictTrips, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, OdometerEnd, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart, FuelTankLevel FROM Trips ORDER BY DateStart DESC", forTypes: ["Int64","String","Double","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date","Int64"])
        
        if(!bSuccess) {
            //Error retrieving Trips
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error retrieving trips"), subtitle: strError , style: .danger)
            banner.show()
        }
    }    
    
    // MARK: ************* Table View Delegates ****************
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return _dictTrips.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell =  tableView.dequeueReusableCell(withIdentifier: "cellTrip", for: indexPath) as! TripTableViewCell
        
        if let trip = Tools.decodeTripFromArray(_dictTrips[indexPath.row]!) {
            cell.labelTripName.text = trip.TripName
            //Date:
            if(Config.sharedInstance.dateFormat == .METRIC) {
               cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(trip.TripStartDate.today2StringNoTime())"
            } else {
                cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(trip.TripStartDate.today2StringNoTime2())"
            }
            
            //Spent:
            cell.labelTotalSpent.text = "\(Translations.sharedInstance.getPrompt4Key("General_Spent")) \((trip.TotalMoney*100).rounded()/100)  \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID))"
            
            //Picture
            if(Tools.checkIfFileExistsAtDocumentsPath(trip.TripImagePath)){
                cell.imageTripPicture.image = Tools.getLocalImageWithPath(trip.TripImagePath)
            } else if(Tools.checkIfFileExistsAtDocumentsPath("DefaultImageTrip1.jpg")) {
                cell.imageTripPicture.image = Tools.getLocalImageWithPath("DefaultImageTrip1.jpg")
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete
        {
            //Eliminar Viaje - Està segur@ de querer eliminar este Viaje?
            let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_delete trips"), message:Translations.sharedInstance.getPrompt4Key("MyTripsViewController_delete trips info"), preferredStyle: .actionSheet)
            
            //Borrar
            let eliminar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Delete"), style: .destructive, handler:
            { (alert) in
                
                //volem esborrar un Viatge
                if let trip = Tools.decodeTripFromArray(self._dictTrips[indexPath.row]!) {
                    var bSuccess = false
                    var strError = ""
                    
                    //Primer esborrem la entrada a la taula Trips i la seva imatge
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Trips", withCondition: "_rowid_ = \(trip.ID)")
                    
                    if(!bSuccess) {
                        //Error deleting trip
                        let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting trips"), subtitle: strError , style: .warning)
                        banner.show()
                        return
                    } else {
                        self.loadTrips()
                        self.tableTrips.reloadData()
                    }
                    
                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(trip.TripImagePath)
                    
                    if(!bSuccess) {
                        //error deleting image trip
                        let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting image trip"), subtitle: strError , style: .warning)
                        banner.show()
                    }
                    
                    //Finalment esborrem totes les possibles expenses i les seves imatges
                    var dictResults = Dictionary<Int,[Any?]>()
                    (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID)", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
                    
                    if(!bSuccess) {
                        //Error occurred while retrieving Expenses associated to this trip
                        let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error retrieving expenses"), subtitle: strError , style: .warning)
                        banner.show()
                        return
                    } else {
                        for rawExpense in dictResults.values {
                            if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                                if(expense.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
                                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(expense.ExpenseImagePath)
                                    
                                    if(!bSuccess) {
                                        //Error deleting  Expense image
                                        let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting image expense"), subtitle: strError , style: .warning)
                                        banner.show()
                                    }
                                }
                            }
                        }
                        
                        //finally we delete the expenses from the table itself
                        (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Expenses", withCondition: "TripID = \(trip.ID)")
                        
                        if(!bSuccess) {
                            //Error deleting trip
                            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting trips"), subtitle: strError , style: .warning)
                            banner.show()
                        }
                    }
                } else {
                    //Error deleting trip
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting trips"), subtitle: "Found nil" , style: .warning)
                    banner.show()
                }
                
                self.toggleEditing()
            })
            
            //Cancelar
            let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
                self.toggleEditing()
                
            }
            
            ac.addAction(eliminar)
            ac.addAction(cancel)
            
            ac.popoverPresentationController?.sourceView=self.view
            ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
            ac.popoverPresentationController?.permittedArrowDirections=[]
            
            self.present(ac, animated: true, completion: nil)
        }
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if(_bSelectTrip2ImportExpenses) {
            _bSelectTrip2ImportExpenses = false
            if let index = tableTrips.indexPathForSelectedRow?.row  {
                if let trip =  Tools.decodeTripFromArray(self._dictTrips[index]!) {
                    self.importExpensesIntoTripID(trip.ID,andIsFullTrip: false)
                }
            }
            return false
        } else if(_bSelectTrip2CombineExpenses) {
            if let index = tableTrips.indexPathForSelectedRow?.row  {
                if let trip =  Tools.decodeTripFromArray(self._dictTrips[index]!) {
                    self.importExpensesIntoTripID(trip.ID,andIsFullTrip: true)
                }
            }
            return false
        } else {
            return true
        }
    }
    
    // MARK: - Navigation
    
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        let backItem = UIBarButtonItem()
        backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
        navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
        
        if(segue.identifier=="segueShowTrip") {
            if let vc = segue.destination as? CurrentTripViewController {
                
                if let index = tableTrips.indexPathForSelectedRow?.row  {
                    vc._currentTrip =  Tools.decodeTripFromArray(self._dictTrips[index]!)
                }
            }
        }
    }
    
    
}
