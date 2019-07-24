//
//  ExportMethodsTableViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 13.05.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import MessageUI
import NotificationBannerSwift
import Zip

class ExportMethodsTableViewController: UITableViewController,MFMailComposeViewControllerDelegate {

    //var _vcExpenses: ExpensesViewController?
    var _reportFile2Delete=""
    var _bSingleExpense = false
    var _expense2Export: Expense?
    var _currentTrip: Trip?
    var _bExportTrip=false
    /// 0 = mostrem totes les opcions, 1 = Només Despesses enabled, 2 = Només Viatge enabled
    var _viewMode = 0
    
    @IBOutlet var labelEmail: UILabel!
    @IBOutlet var labelAirdrop: UILabel!
    @IBOutlet var labelEmailViatge: UILabel!
    @IBOutlet var labelAirdropViatge: UILabel!
    @IBOutlet var cellExpensexEmail: UIView!
    @IBOutlet var cellExpensexAirDrop: UIView!
    @IBOutlet var cellTripxEmail: UIView!
    @IBOutlet var cellTripxAirDrop: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        loadPrompts()
        
        if(_viewMode == 1) {
            cellTripxEmail.alpha = 0.3
            cellTripxAirDrop.alpha = 0.3
        } else if(_viewMode == 2) {
            cellExpensexEmail.alpha = 0.3
            cellExpensexAirDrop.alpha = 0.3
        }
    }

    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("ExportMethodsTableViewController_Title")
        self.labelEmail.text = Translations.sharedInstance.getPrompt4Key("ExportMethodsTableViewController_byemail")
        self.labelAirdrop.text = Translations.sharedInstance.getPrompt4Key("ExportMethodsTableViewController_byairdrop")
        self.labelEmailViatge.text = Translations.sharedInstance.getPrompt4Key("ExportMethodsTableViewController_byemail")
        self.labelAirdropViatge.text = Translations.sharedInstance.getPrompt4Key("ExportMethodsTableViewController_byairdrop")
    }
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return 2
    }

    //MARK: ***************** CALCULATIONS ***************
    func exportByEmail(){
        //Check to see the device can send email.
        if( MFMailComposeViewController.canSendMail() )
        {
            //print("Can send email.")
            let date = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd"
            let dateResult = formatter.string(from: date)
            
            let mailComposer = MFMailComposeViewController()
            mailComposer.mailComposeDelegate = self
            
            if(_bSingleExpense){
                if let expense = _expense2Export {
                    if let trip = _currentTrip {
                        //Gasto del Viaje
                        mailComposer.setSubject("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportSubjectSingleExpense")) - \(trip.TripName) \(trip.TripStartDate.today2StringNoTime())")
                        
                        //Summary of the expense
                        //Expense Type:
                        //Description:
                        //Comments:
                        //Date:
                        //Value:
                        //Location/From:
                        //To:
                        //Pricex liter:
                        //Odometer:
                        //Distance to ignore:
                        //Report created by My Trip Assistant (tm)
                        
                        var msgBody = "\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_singleReportExpenseSummary"))\n\n\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_singleReportExpenseType")) \(Tools.toStringLocalizedFromExpenseType( expense.ExpenseType))\n\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_description")) \(expense.ExpenseDescription)\n\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_comments")) \(expense.Comments)\n\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_expensedate")) \(expense.ExpenseDate.today2StringNoTime())\n\(Translations.sharedInstance.getPrompt4Key("TripLocations_Spent")): \(expense.ExpenseValue) \(expense.CurrencyUsed)\n\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_singleReportExpenseFrom")) \(expense.Location1)\n"
                        
                       if(expense.ExpenseType == .PETROL){
                        msgBody += "\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_pricexliter")) \(Config.sharedInstance.getVolumeUnit()): \( expense.PricexLiter) \(expense.CurrencyUsed)\n\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_odometer")) \(expense.OdometerEnd)\n\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_km2ignore")) \(expense.Distance2Ignore) \(Config.sharedInstance.getDistanceUnit())\n"
                        } else if(expense.ExpenseType == .TRANSPORT){
                            msgBody += "\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_to")) \( expense.Location2)\n"
                        }
                        
                         msgBody += "\n\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportCretedBy"))\n\n"
                        
                        mailComposer.setMessageBody(msgBody, isHTML: false)
                        
                        addImage2EmailComposer(mailComposer, andImagePath: expense.ExpenseImagePath)
                        
                        self.present(mailComposer, animated: true, completion: nil)
                    }
                }
            } else {
                if let trip = _currentTrip {
                    //Set the subject and message of the email
                    //Trip Expenses Summary
                mailComposer.setSubject("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportSubject")) - \(trip.TripName) \(trip.TripStartDate.today2StringNoTime())")
                    //Trip Expenses Summary
                    //Name:
                    //Description:
                    //Start Date:
                    //Total Expense:
                    //Report created by My Trip Assistant (tm)
                    mailComposer.setMessageBody("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportSubject"))\n\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripname")) \(trip.TripName)\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripdescription")) \(trip.TripDescription)\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_startDate")) \(trip.TripStartDate.today2StringNoTime())\n\(Translations.sharedInstance.getPrompt4Key("General_Spent")) \(trip.TotalMoney) \(Config.sharedInstance.currencySymbol)\n\n\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportCretedBy"))\n\n", isHTML: false)
                    
                    let reportFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesSummary - \(dateResult).csv")
                    self._reportFile2Delete = "TripExpensesSummary - \(dateResult).csv"
                    
                    do
                    {
                        try exportExpensesToCSV(Filename: reportFile, andAddAttachmentsTo: mailComposer)
                    }
                    catch _ as NSError
                    {
                        //error exporting expenses
                        //                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
                        //                    banner.show()
                    }
                    
                    if let fileData = NSData(contentsOfFile: reportFile.path)
                    {
                        print("File data loaded.")
                        mailComposer.addAttachmentData(fileData as Data, mimeType: "text/csv", fileName: "TripExpensesSummary - \(dateResult)")
                    }
                    //mailComposer.view.tintColor = UIColor.black  //by apple policy, not recommended to change the email composer UI
                    self.present(mailComposer, animated: true, completion: nil)
                }
            }
        } else {
            let banner = NotificationBanner(title: "ERROR!", subtitle: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorEmailAccount"), style: .warning)
            banner.show()
        }
    }
    func exportTripByEmail(){
        //Check to see the device can send email.
        if( MFMailComposeViewController.canSendMail() )
        {
            //print("Can send email.")
            let date = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd"
            let dateResult = formatter.string(from: date)
            
            let mailComposer = MFMailComposeViewController()
            mailComposer.mailComposeDelegate = self
            
            
                if let trip = _currentTrip {
                    //Set the subject and message of the email
                    //Trip Expenses Summary
                    mailComposer.setSubject("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportSubject")) - \(trip.TripName) \(trip.TripStartDate.today2StringNoTime())")
                    //Trip Expenses Summary
                    //Name:
                    //Description:
                    //Start Date:
                    //Total Expense:
                    //Vehicle:
                    //Total Distance:
                    //Avge Consumptionx100:
                    //Avge Consumption Single:
                    //Distance x Liter:
                    //Distance x Refueling:
                    //Report created by My Trip Assistant (tm)
                    mailComposer.setMessageBody("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportSubject"))\n\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripname")) \(trip.TripName)\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripdescription")) \(trip.TripDescription)\n\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_startDate")) \(trip.TripStartDate.today2StringNoTime())\n\(Translations.sharedInstance.getPrompt4Key("General_Spent")) \(trip.TotalMoney) \(Config.sharedInstance.currencySymbol)\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_vehicle")) \(Tools.getVehicleWithID( trip.VehicleID)?.VehicleName ?? "None")\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_trip total distance")) \((trip.TotalDistance*1000).rounded()/1000) \(Config.sharedInstance.getDistanceUnit())\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption")): \((trip.AvgeConsumptionx100*100).rounded()/100) (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false)))\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption")): \((trip.AvgeConsumption*100).rounded()/100)   (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: true)))\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance")): \((trip.AvgeDistancePerLitre*100).rounded()/100)   (\(Config.sharedInstance.getDistanceUnit())/\(Config.sharedInstance.getVolumeUnit()))\n\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance x refueling")): \((trip.AvgeDistanceRefueling*100).rounded()/100)   (\(Config.sharedInstance.getDistanceUnit()))\n\n\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_reportCretedBy"))\n\n", isHTML: false)
                    
                    let reportFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesSummary - \(dateResult).csv")
                    self._reportFile2Delete = "TripExpensesSummary - \(dateResult).csv"
                    
                    do
                    {
                        try exportExpensesToCSV(Filename: reportFile, andAddAttachmentsTo: mailComposer)
                    }
                    catch _ as NSError
                    {
                        //error exporting expenses
                        //                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
                        //                    banner.show()
                    }
                    
                    addImage2EmailComposer(mailComposer, andImagePath: trip.TripImagePath)
                    
                    if let fileData = NSData(contentsOfFile: reportFile.path)
                    {
                        print("File data loaded.")
                        mailComposer.addAttachmentData(fileData as Data, mimeType: "text/csv", fileName: "TripExpensesSummary - \(dateResult)")
                    }
                    //mailComposer.view.tintColor = UIColor.black  //by apple policy, not recommended to change the email composer UI
                    self.present(mailComposer, animated: true, completion: nil)
                }
            
        } else {
            let banner = NotificationBanner(title: "ERROR!", subtitle: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorEmailAccount"), style: .warning)
            banner.show()
        }
    }
    func exportExpensesToCSV(Filename filename: URL, andAddAttachmentsTo mailComposer:MFMailComposeViewController) throws -> Void {
        do
        {
            //tipo gasto \t fecha \t nombre \t valor \t Moneda \t lugar/desde \t hasta \t pricexl \t odometer \t km2ignore \t comentarios
            var writeString = Translations.sharedInstance.getPrompt4Key("ExpensesViewController_exportExpensesHeader") + "\n"
            
            var expenses = [Expense]()
            (_,expenses,_) = Tools.getExpensesForTripWithID(_currentTrip!.ID)
            
            for expens in expenses {
                switch expens.ExpenseType{
                case .PETROL:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerEnd)\t\(expens.Distance2Ignore)\t\(expens.Comments)\n"
                case .TOLLS:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
                case .ACCOMODATION:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
                case .TRANSPORT:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
                case .FOOD:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
                case .OTHERS:
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
                }
                
                addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
            }
            
            do {
                try writeString.write(to: filename, atomically: false, encoding: String.Encoding.utf8)
            }
            catch let ohNo as NSError
            {
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
                banner.show()
                throw ohNo
            }

//            if let expenses = _vcExpenses {
//                for expens in expenses._petrolExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerEnd)\t\(expens.Distance2Ignore)\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//                for expens in expenses._tollExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//                for expens in expenses._accomodationExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//                for expens in expenses._transportExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//                for expens in expenses._foodExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//                for expens in expenses._otherExpenses {
//                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.ExpenseDescription)\t\(expens.ExpenseValue)\t\(expens.CurrencyUsed)\t\(expens.Location1)\t\(expens.Location2)\t\t\t\t\(expens.Comments)\n"
//
//                    addImage2EmailComposer(mailComposer, andImagePath: expens.ExpenseImagePath)
//                }
//
//                do
//                {
//                    try writeString.write(to: filename, atomically: false, encoding: String.Encoding.utf8)
//                }
//                catch let ohNo as NSError
//                {
//                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
//                    banner.show()
//                    throw ohNo
//                }
//            }
        }
        catch let error as NSError
        {
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: error.localizedDescription , style: .warning)
            banner.show()
            throw error
        }
    }
    func addImage2EmailComposer(_ mailComposer:MFMailComposeViewController, andImagePath imagePath: String){
        
        if((imagePath != "Expenses/DefaultExpense.jpg") && (imagePath != "DefaultImageTrip1.jpg") && (imagePath != "")){
            let file = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(imagePath)
            
            if let fileData = NSData(contentsOfFile: file.path)
            {
                mailComposer.addAttachmentData(fileData as Data, mimeType: "image/jpeg", fileName: imagePath.replacingOccurrences(of: "Expenses/", with: ""))
            }
        }
    }
    func sendByAirdrop() {
        //primer comprimim les fotos i exportem la info
        let reportFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesSummary.csv")
        
        var imagePaths = exportExpensesToCSVAndGetImagePaths(Filename: reportFile)
        imagePaths.append(reportFile)
        
        do{
            let file = try Zip.quickZipFiles(imagePaths, fileName: "Archive")
            print(file)
            _ = Tools.deleteFileAtDocumentDirWithName(reportFile.lastPathComponent)
            
            let renamedFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesData.MyTrip")
            
            if(FileManager.default.fileExists(atPath: renamedFile.path)){
                _ = try FileManager.default.removeItem(at: renamedFile)
            }
            
            _ = try FileManager.default.moveItem(at: file, to: renamedFile)
            
            let data = AirDropCustomData(withURL: renamedFile, andSubject: "My Trip Assistant Expenses Information")
            
            let activityViewController = UIActivityViewController(activityItems: [data], applicationActivities: nil)
            activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
            
            // exclude some activity types from the list (optional)
            activityViewController.excludedActivityTypes = [
                UIActivity.ActivityType.assignToContact,
                UIActivity.ActivityType.postToTwitter,
                 UIActivity.ActivityType.postToWeibo,
                 UIActivity.ActivityType.message,
                 UIActivity.ActivityType.mail,
                 UIActivity.ActivityType.print,
                 UIActivity.ActivityType.copyToPasteboard,
                 UIActivity.ActivityType.assignToContact,
                 UIActivity.ActivityType.saveToCameraRoll,
                 UIActivity.ActivityType.addToReadingList,
                 UIActivity.ActivityType.postToFlickr,
                 UIActivity.ActivityType.postToVimeo,
                 UIActivity.ActivityType.postToTencentWeibo,
            UIActivity.ActivityType.addToReadingList,
            UIActivity.ActivityType.openInIBooks]
            
            // present the view controller
            self.present(activityViewController, animated: true, completion: nil)
            
            
        } catch let error as NSError {
            let banner = NotificationBanner(title: "Error compressing information", subtitle: error.localizedDescription , style: .warning)
            banner.show()
        }
        
        
    }
    func createDefaultTripInfoFile(Filename filename: URL){
        var writeString = ""
        
        if let trip = _currentTrip {
            //Name =
            //Description =
            //Start Date =
            //Odometer Start =
            //Odometer End =
            //Image Name =
            
            writeString += "Name = \(trip.TripName)\nDescription =  \(trip.TripDescription)\nStart Date =  \(trip.TripStartDate.today2StringNoTime())\nOdometer Start = \(trip.OdometerStart)\nOdometer End = \(trip.OdometerEnd)\nImage Name = \(trip.TripImagePath)"
        }
        
        do
        {
            try writeString.write(to: filename, atomically: false, encoding: String.Encoding.utf8)
        }
        catch let ohNo as NSError
        {
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
            banner.show()
        }
    }
    func sendTripByAirdrop() {
        //primer comprimim les fotos i exportem la info
        let reportFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripExpensesSummary.csv")
        
        var imagePaths = exportExpensesToCSVAndGetImagePaths(Filename: reportFile)
        imagePaths.append(reportFile)
        
        let tripInfoFile  = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripGeneralInfo.txt")
        createDefaultTripInfoFile(Filename: tripInfoFile)
        imagePaths.append(tripInfoFile)
        
        
        do{
            let file = try Zip.quickZipFiles(imagePaths, fileName: "Archive")
            print(file)
            _ = Tools.deleteFileAtDocumentDirWithName(reportFile.lastPathComponent)
            
            let renamedFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("TripFullInfoData.MyTrip")
            
            if(FileManager.default.fileExists(atPath: renamedFile.path)){
                _ = try FileManager.default.removeItem(at: renamedFile)
            }
            
            _ = try FileManager.default.moveItem(at: file, to: renamedFile)
            
            let data = AirDropCustomData(withURL: renamedFile, andSubject: "My Trip Assistant - Full Trip Information")
            
            let activityViewController = UIActivityViewController(activityItems: [data], applicationActivities: nil)
            activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
            
            // exclude some activity types from the list (optional)
            activityViewController.excludedActivityTypes = [
                UIActivity.ActivityType.assignToContact,
                UIActivity.ActivityType.postToTwitter,
                UIActivity.ActivityType.postToWeibo,
                UIActivity.ActivityType.message,
                UIActivity.ActivityType.mail,
                UIActivity.ActivityType.print,
                UIActivity.ActivityType.copyToPasteboard,
                UIActivity.ActivityType.assignToContact,
                UIActivity.ActivityType.saveToCameraRoll,
                UIActivity.ActivityType.addToReadingList,
                UIActivity.ActivityType.postToFlickr,
                UIActivity.ActivityType.postToVimeo,
                UIActivity.ActivityType.postToTencentWeibo,
                UIActivity.ActivityType.addToReadingList,
                UIActivity.ActivityType.openInIBooks]
            
            // present the view controller
            self.present(activityViewController, animated: true, completion: nil)
            
            
        } catch let error as NSError {
            let banner = NotificationBanner(title: "Error compressing information", subtitle: error.localizedDescription , style: .warning)
            banner.show()
        }
        
        
    }
    func exportExpensesToCSVAndGetImagePaths(Filename filename: URL) -> [URL] {
        
        var urlPaths = [URL]()
        do
        {
            var writeString = ""
            
            if(_bSingleExpense){
                if let expens = _expense2Export {
                    writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    
                    if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
                        if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
                        urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
                        }
                    }
                }
            } else {
                //volem enviar totes les despeses i imatges d'un determinat viatge
                var expenses = [Expense]()
                (_,expenses,_) = Tools.getExpensesForTripWithID(_currentTrip!.ID)
                
                for expens in expenses {
                    switch expens.ExpenseType{
                    case .PETROL:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    case .TOLLS:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    case .ACCOMODATION:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    case .TRANSPORT:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    case .FOOD:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    case .OTHERS:
                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
                    }
                    
                    if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
                        if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
                    urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
                        }
                    }
                }
                
                do {
                    try writeString.write(to: filename, atomically: false, encoding: String.Encoding.utf8)
                }
                catch let ohNo as NSError
                {
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
                    banner.show()
                    throw ohNo
                }
//                if let expenses = _vcExpenses {
//                    for expens in expenses._petrolExpenses {
//                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                        urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                    for expens in expenses._tollExpenses {
//                       writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                    for expens in expenses._accomodationExpenses {
//                       writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                    for expens in expenses._transportExpenses {
//                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                    for expens in expenses._foodExpenses {
//                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                    for expens in expenses._otherExpenses {
//                        writeString += "\(Tools.toStringLocalizedFromExpenseType(expens.ExpenseType))\t\(expens.ExpenseDescription)\t\(expens.ExpenseDate.today2StringNoTime())\t\(expens.Comments)\t\(expens.ExpenseImagePath)\t\(expens.Location1)\t\(expens.Location2)\t\(expens.PricexLiter)\t\(expens.OdometerStart)\t\(expens.OdometerEnd)\t\(expens.ExpenseValue)\t\(expens.Distance2Ignore)\t\(expens.CurrencyUsed)\n"
//
//                        if(expens.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                            if(Tools.checkIfFileExistsAtDocumentsPath(expens.ExpenseImagePath)){
//                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(expens.ExpenseImagePath))
//                            }
//                        }
//                    }
//                }
//
                if(_bExportTrip) {
                    //we also add the picture of the trip
                    if let trip = _currentTrip {
                        if((trip.TripImagePath != "DefaultImageTrip1.jpg") && (trip.TripImagePath != "")) {
                            if(Tools.checkIfFileExistsAtDocumentsPath(trip.TripImagePath)){
                            urlPaths.append(Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent(trip.TripImagePath))
                            }
                        }
                    }
                }
            }
            do
            {
                try writeString.write(to: filename, atomically: false, encoding: String.Encoding.utf8)
            }
            catch let ohNo as NSError
            {
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: ohNo.localizedDescription , style: .warning)
                banner.show()
                throw ohNo
            }
        }
        catch let error as NSError
        {
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorsavingExpenseReport"), subtitle: error.localizedDescription , style: .warning)
            banner.show()
        }
        
        return urlPaths
    }
    
    // MARK: **************** EMAIL Composer delegate ***************
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?)
    {
        self.dismiss(animated: true, completion: nil)
        _ = Tools.deleteFileAtDocumentDirWithName(_reportFile2Delete)
    }
    
    // MARK: **************** TABLE Delegates ****************
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if(indexPath.section == 0) {
            //expenses
            if(_viewMode != 2) {
                if(indexPath.row == 0) {
                    //email
                    exportByEmail()
                } else if(indexPath.row == 1) {
                    sendByAirdrop()
                    //airdrop
                }
            }
        } else {
            //trip
            if(_viewMode != 1) {
                _bExportTrip = true
                if(indexPath.row == 0) {
                    //email
                    exportTripByEmail()
                } else if(indexPath.row == 1) {
                    sendTripByAirdrop()
                    //airdrop
                }
            }
        }
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if(section == 0) {
            return Translations.sharedInstance.getPrompt4Key("ExpensesViewController_ExpensesHeader")
        } else {
            return Translations.sharedInstance.getPrompt4Key("ExpensesViewController_TripHeader")
        }
    }
    
    
    /*
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "reuseIdentifier", for: indexPath)

        // Configure the cell...

        return cell
    }
    */

    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
