//
//  CurrentTripViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 04.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift

class CurrentTripViewController: UIViewController,UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    
    var _currentTrip: Trip?
    var _imagePicker: UIImagePickerController!
    var _expenses = [Expense]()
    var _fromCamera=true

    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var labelTripName: UILabel!
    @IBOutlet var labelTripDate: UILabel!
    @IBOutlet var labelTripDescription: UITextView!
    @IBOutlet var labelVehicle: UILabel!
    @IBOutlet var labelVehicleValue: UILabel!
    @IBOutlet var labelOdometer: UILabel!
    @IBOutlet var labelOdometerValue: UILabel!
    @IBOutlet var labelTotalDistance: UILabel!
    @IBOutlet var labelTotalDistanceValue: UILabel!
    @IBOutlet var labelAvgeConsumptionX100: UILabel!
    @IBOutlet var labelAvgeConsumptionSingle: UILabel!
    @IBOutlet var labelAvgeConsumptionX100Value: UILabel!
    @IBOutlet var labelAvgeConsumptionSingleValue: UILabel!
    @IBOutlet var labelDistancexLiter: UILabel!
    @IBOutlet var labelDistancexLiterValue: UILabel!
    @IBOutlet var labelDistancexRefueling: UILabel!
    @IBOutlet var labelDistancexRefuelingValue: UILabel!
    @IBOutlet var labelTotalSpent: UILabel!
    @IBOutlet var labelTotalSpentValue: UILabel!
    @IBOutlet var labelPetrol: UILabel!
    @IBOutlet var labelPetrolValue: UILabel!
    @IBOutlet var labelTolls: UILabel!
    @IBOutlet var labelTollsValue: UILabel!
    @IBOutlet var labelAccomodation: UILabel!
    @IBOutlet var labelAccomodationValue: UILabel!
    @IBOutlet var labelFood: UILabel!
    @IBOutlet var labelFoodValue: UILabel!
    @IBOutlet var labelOthers: UILabel!
    @IBOutlet var labelOthersValue: UILabel!
    @IBOutlet var buttonAddExpense: UIButton!
    @IBOutlet var buttonManageExpenses: UIButton!
    @IBOutlet var imageTripPicture: UIImageView!
    @IBOutlet var labelTransport: UILabel!
    @IBOutlet var labelTransportValue: UILabel!
    @IBOutlet var buttonLocations: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        let editButton: UIBarButtonItem = UIBarButtonItem.init(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_edit trip"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.editButtonClicked(_:)))
//
//        self.navigationItem.rightBarButtonItem = editButton

        let editButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Edit.png"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.editButtonClicked(_:)))
        let shareButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Send.png"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.shareButtonClicked(_:)))
        
        self.navigationItem.rightBarButtonItems = [shareButton, editButton]

        
        
        _imagePicker =  UIImagePickerController()
        _imagePicker.delegate = self
        _imagePicker.sourceType = .photoLibrary
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        if let trip = _currentTrip {
            if(Tools.checkIfFileExistsAtDocumentsPath(trip.TripImagePath)) {
                imageTripPicture.image = Tools.getLocalImageWithPath(trip.TripImagePath)
            }
            self.labelTripName.text = trip.TripName
            self.labelTripDate.text = trip.TripStartDate.toLongDateString()
            self.labelTripDescription.text = trip.TripDescription
            
            if let vehic = Tools.getVehicleWithID(trip.VehicleID) {
                self.labelVehicleValue.text = vehic.VehicleName
            } else {
                //Vehicle not found
                self.labelVehicleValue.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_vehicle not found")
            }
            
            loadPrompts()
            calculateExpensesForTrip(trip)
        }
    }
    
    @IBAction func imageTapped(_ sender: UITapGestureRecognizer)
    {
        //Seleccionar Imagen - Elegir fuente de la imagen. \nSe recomienda utilizar imagenes en formato apaisado
        let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Select image"), message: Translations.sharedInstance.getPrompt4Key("General_Select image source"), preferredStyle: .actionSheet)
        
        //Ampliar Imagen
        let zoom = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Zoom in"), style: .destructive, handler: { (alert) in
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "sceneImageZoom") as! ImageZoomViewController
            
            popOverVC._image2Use = self.imageTripPicture.image
            self.addChild(popOverVC)
            popOverVC.view.frame = self.view.frame
            self.view.addSubview(popOverVC.view)
            popOverVC.didMove(toParent: self)
        })
        
        //Cámara
        let camera = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Camera"), style: .default, handler: { (alert) in
            self._fromCamera=true
            self.openCamera()
        })
        //Galería
        let gallery = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Gallery"), style: .default) { (alert) in
            self._fromCamera=false
            self.openGallary()
        }
        //Cancel
        let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
            
        }
        
        ac.addAction(zoom)
        ac.addAction(camera)
        ac.addAction(gallery)
        ac.addAction(cancel)
        
        ac.popoverPresentationController?.sourceView=self.view
        ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
        ac.popoverPresentationController?.permittedArrowDirections=[]
        
        self.present(ac, animated: true, completion: nil)
    }
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_title")
        self.buttonAddExpense.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_add expense"), for: UIControl.State.normal)
    self.buttonManageExpenses.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_manage expenses"), for: UIControl.State.normal)
    self.buttonLocations.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_locations"), for: UIControl.State.normal)
        labelVehicle.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_vehicle")
        labelOdometer.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_odometer start")
        labelTotalDistance.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_trip total distance")
        labelAvgeConsumptionX100.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption")):"
        labelAvgeConsumptionSingle.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption")):"
        labelDistancexLiter.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance")):"
        labelDistancexRefueling.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance x refueling")):"
        
        labelTotalSpent.text = Translations.sharedInstance.getPrompt4Key("General_Spent")
        labelPetrol.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol")):"
        labelFood.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food")):"
        labelTolls.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls")):"
        labelTransport.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport")):"
        labelAccomodation.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation")):"
        labelOthers.text = "- \(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others")):"
        
        
        
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/7597041694"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    @objc func editButtonClicked(_ sender: AnyObject){
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneNewTrip") as! AddTripViewController
        vc._trip2Modify = self._currentTrip
        vc._bModification = true
        vc._vcCurrentTrip = self
        
        let backItem = UIBarButtonItem()
        backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
        navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func shareButtonClicked(_ sender: AnyObject){
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneExportMethods") as! ExportMethodsTableViewController
        vc._currentTrip = self._currentTrip
        vc._bExportTrip = true
        vc._bSingleExpense = false
        vc._viewMode = 2
        
        let backItem = UIBarButtonItem()
        backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
        navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
        navigationController?.pushViewController(vc, animated: true)
    }
    
    func calculateExpensesForTrip(_ trip: Trip) {
        var dMaxOdometer = 0.0
        var dTotalPetrol = 0.0
        var dTotalTolls = 0.0
        var dTotalFood = 0.0
        var dTotalTransport = 0.0
        var dTotalAccomodation = 0.0
        var dTotalOthers = 0.0
        var petrolExpenses = [Expense]()
        var dTotalDistanceToIgnore = 0.0
        _expenses.removeAll()
        
        var bSuccess = false
        var strError = ""
        var dictResults = Dictionary<Int,[Any?]>()
        
        (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore, CurrencyUsed FROM Expenses WHERE TripID = \(trip.ID) ORDER BY ExpenseDate,_rowid_", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double","String"])
        
        if(!bSuccess) {
            // "Error occurred while retrieving Expenses"
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error retrieving expenses"), subtitle: strError , style: .warning)
            banner.show()
        } else {
            for rawExpense in dictResults.values {
                if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                    _expenses.append(expense)
                    switch expense.ExpenseType{
                        case .ACCOMODATION:
                            dTotalAccomodation = dTotalAccomodation + expense.ExpenseValue
                        case .FOOD:
                            dTotalFood = dTotalFood + expense.ExpenseValue
                        case .OTHERS:
                            dTotalOthers = dTotalOthers + expense.ExpenseValue
                        case .PETROL:
                            dTotalPetrol = dTotalPetrol + expense.ExpenseValue
                            if(dMaxOdometer < expense.OdometerEnd) {
                                dMaxOdometer = expense.OdometerEnd
                            }
                            
                            dTotalDistanceToIgnore = dTotalDistanceToIgnore + expense.Distance2Ignore
                            petrolExpenses.append(expense)
                        case .TOLLS:
                            dTotalTolls = dTotalTolls + expense.ExpenseValue
                        case .TRANSPORT:
                            dTotalTransport = dTotalTransport + expense.ExpenseValue
                    }
                }
            }
        }
        var updatedTrip = trip
        
        if(trip.OdometerEnd < dMaxOdometer) {
            updatedTrip.TotalDistance = (dMaxOdometer - dTotalDistanceToIgnore - trip.OdometerStart) > 0 ? (dMaxOdometer - dTotalDistanceToIgnore - trip.OdometerStart) : 0
        } else {
            updatedTrip.TotalDistance = (trip.OdometerEnd - trip.OdometerStart) > 0 ? (trip.OdometerEnd - trip.OdometerStart) : 0
        }
        updatedTrip.TotalMoney = dTotalPetrol + dTotalOthers + dTotalFood + dTotalAccomodation + dTotalTolls + dTotalTransport
        
        self.labelOdometerValue.text = "\((updatedTrip.OdometerStart*1000).rounded()/1000) \(Config.sharedInstance.getDistanceUnit())"
        self.labelTotalDistanceValue.text = "\((updatedTrip.TotalDistance*1000).rounded()/1000) \(Config.sharedInstance.getDistanceUnit())"
        self.labelTotalSpentValue.text = "\((updatedTrip.TotalMoney*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID))"
        self.labelPetrolValue.text = "\((dTotalPetrol*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .PETROL))"
        self.labelTollsValue.text = "\((dTotalTolls*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .TOLLS))"
        self.labelAccomodationValue.text = "\((dTotalAccomodation*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .ACCOMODATION))"
        self.labelFoodValue.text = "\((dTotalFood*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .FOOD))"
        self.labelOthersValue.text = "\((dTotalOthers*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .OTHERS))"
         self.labelTransportValue.text = "\((dTotalTransport*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: trip.ID, andExpenseType: .TRANSPORT))"
        
        //ara calculem els consums
        if(petrolExpenses.count > 0) {
            var avgeConsx100 = 0.0
            var avgeCons = 0.0
            var avgeDistancexLiter = 0.0
            var avgeDistancexRefuel = 0.0
            var iValues2Ignore = 0
            var iValues2IgnoreRefuel = 0
            
            for i in 0 ..< petrolExpenses.count {
                let expense = petrolExpenses[i]                
                    let distance = expense.OdometerEnd - expense.OdometerStart
                    var liters = expense.ExpenseValue / expense.PricexLiter
                    
                    if( i == 0 && trip.FuelTankLevel == 0) {
                        //la primera despesa de petroli la ignorem ja que teniem el deposit buit al començar el viatge, sino ens donarà unes mitjes irreals
                        iValues2Ignore = iValues2Ignore + 1
                        iValues2IgnoreRefuel = iValues2IgnoreRefuel + 1
                    } else if( i == 0 && trip.FuelTankLevel == 1) {
                        //1/4 depòsit ple. La primera despesa de petroli la compensem, sino ens donarà unes mitjes irreals
                        liters = liters/4
                        
                        if(expense.Distance2Ignore > 0) {
                            liters = ((distance-expense.Distance2Ignore)*liters)/distance
                        }
                        
                        avgeDistancexRefuel = avgeDistancexRefuel + (distance-expense.Distance2Ignore)
                        avgeConsx100 = avgeConsx100 + (liters*100/(distance-expense.Distance2Ignore))
                        avgeCons = avgeCons + (liters/(distance-expense.Distance2Ignore))
                        avgeDistancexLiter = avgeDistancexLiter + ((distance-expense.Distance2Ignore)/liters)
                    } else if( i == 0 && trip.FuelTankLevel == 2) {
                        //1/2 depòsit ple. La primera despesa de petroli la compensem, sino ens donarà unes mitjes irreals
                        liters = liters/2
                        
                        if(expense.Distance2Ignore > 0) {
                            liters = ((distance-expense.Distance2Ignore)*liters)/distance
                        }
                        
                        avgeDistancexRefuel = avgeDistancexRefuel + (distance-expense.Distance2Ignore)
                        avgeConsx100 = avgeConsx100 + (liters*100/(distance-expense.Distance2Ignore))
                        avgeCons = avgeCons + (liters/(distance-expense.Distance2Ignore))
                        avgeDistancexLiter = avgeDistancexLiter + ((distance-expense.Distance2Ignore)/liters)
                    } else if( i == 0 && trip.FuelTankLevel == 3) {
                        //3/4 depòsit ple. La primera despesa de petroli la compensem, sino ens donarà unes mitjes irreals
                        liters = liters*3/4
                        
                        if(expense.Distance2Ignore > 0) {
                            liters = ((distance-expense.Distance2Ignore)*liters)/distance
                        }
                        
                        avgeDistancexRefuel = avgeDistancexRefuel + (distance-expense.Distance2Ignore)
                        avgeConsx100 = avgeConsx100 + (liters*100/(distance-expense.Distance2Ignore))
                        avgeCons = avgeCons + (liters/(distance-expense.Distance2Ignore))
                        avgeDistancexLiter = avgeDistancexLiter + ((distance-expense.Distance2Ignore)/liters)
                    }  else {
                        if(expense.Distance2Ignore > 0) {
                            liters = ((distance-expense.Distance2Ignore)*liters)/distance
                        }
                        
                        avgeDistancexRefuel = avgeDistancexRefuel + (distance-expense.Distance2Ignore)
                        avgeConsx100 = avgeConsx100 + (liters*100/(distance-expense.Distance2Ignore))
                        avgeCons = avgeCons + (liters/(distance-expense.Distance2Ignore))
                        avgeDistancexLiter = avgeDistancexLiter + ((distance-expense.Distance2Ignore)/liters)
                    }
               // }
            }
            if(Double(petrolExpenses.count) - Double(iValues2Ignore) > 0) {
                if(Double(petrolExpenses.count) - Double(iValues2IgnoreRefuel) > 0) {
                    avgeDistancexRefuel = avgeDistancexRefuel / (Double(petrolExpenses.count) - Double(iValues2IgnoreRefuel))
                }
                avgeConsx100 = avgeConsx100 / (Double(petrolExpenses.count) - Double(iValues2Ignore))
                avgeCons = avgeCons / (Double(petrolExpenses.count) - Double(iValues2Ignore))
                avgeDistancexLiter = avgeDistancexLiter / (Double(petrolExpenses.count) - Double(iValues2Ignore))
                
                updatedTrip.AvgeConsumption = avgeCons
                updatedTrip.AvgeConsumptionx100 = avgeConsx100
                updatedTrip.AvgeDistancePerLitre = avgeDistancexLiter
                updatedTrip.AvgeDistanceRefueling = avgeDistancexRefuel
                
                self.labelAvgeConsumptionX100Value.text = "\((updatedTrip.AvgeConsumptionx100*100).rounded()/100) (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false)))"
                self.labelAvgeConsumptionSingleValue.text = "\((updatedTrip.AvgeConsumption*100).rounded()/100)   (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: true)))"
                self.labelDistancexLiterValue.text = "\((updatedTrip.AvgeDistancePerLitre*100).rounded()/100)   (\(Config.sharedInstance.getDistanceUnit())/\(Config.sharedInstance.getVolumeUnit()))"
                self.labelDistancexRefuelingValue.text = "\((updatedTrip.AvgeDistanceRefueling*100).rounded()/100)   (\(Config.sharedInstance.getDistanceUnit()))"
                calculateConsumesForVehicleID(updatedTrip.VehicleID)
            } else {
                self.labelAvgeConsumptionX100Value.text = "NA"
                self.labelAvgeConsumptionSingleValue.text = "NA"
                self.labelDistancexLiterValue.text = "NA"
                self.labelDistancexRefuelingValue.text = "NA"
                //Not enough data to calculate averages / At least 1 petrol receipt must be without a Distance to ignore value
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_error not enoughdata"), subtitle: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_error missing petrol without ignore") , style: .warning)
                banner.show()
            }
        } else {
            self.labelAvgeConsumptionX100Value.text = "NA"
            self.labelAvgeConsumptionSingleValue.text = "NA"
            self.labelDistancexLiterValue.text = "NA"
            self.labelDistancexRefuelingValue.text = "NA"
        }
        
        //UPDATEJEM BD
        //Primer el Current Trip
        var objects = [Any]()
        objects.append(updatedTrip.TotalDistance)
        objects.append(updatedTrip.TotalMoney)
        objects.append(updatedTrip.AvgeConsumption)
        objects.append(updatedTrip.AvgeConsumptionx100)
        objects.append(updatedTrip.AvgeDistancePerLitre)
        objects.append(updatedTrip.AvgeDistanceRefueling)
        
        (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["TotalDistance","TotalMoney","AvgeConsumptionSingle","AvgeConsumptionX100","AvgeDistancePerLitre","AvgeKMxDeposit"], andValues: objects, withCondition: "_rowid_ = \(updatedTrip.ID)")
        
        if(!bSuccess){
            //There was a problem saving the changes for this Trip, please try again. / error
            Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorsavingchanges")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
        } else {
            self._currentTrip = updatedTrip
        }
        
        //Després els valors del vehicle en us (en cas de que no sigui un dels estàndards
        if(dMaxOdometer > updatedTrip.OdometerStart && updatedTrip.VehicleID > 4) {
            objects.removeAll()
            objects.append(dMaxOdometer)
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Vehicles", withColumnNames: ["Odometer"], andValues: objects, withCondition: "_rowid_ = \(updatedTrip.VehicleID)")
            
            if(!bSuccess){
                //There was a problem updating the Odometer for this Vehicle.
                Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorUpdatingOdometer")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
        }
    }
    
    func calculateConsumesForVehicleID(_ vehicleID:Int) {
        var bSuccess = false
        var strError = ""
        var dictResults = Dictionary<Int,[Any?]>()
        
        (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart, FuelTankLevel FROM Trips WHERE VehicleID = \(vehicleID)", forTypes: ["Int64","String","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date","Int64"])
        
        if(!bSuccess) {
            // Error occurred while calculating Vehicle average values
            let banner = NotificationBanner(title: "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorCalculatingVehicleAvges"))", subtitle: strError , style: .danger)
            banner.show()
        } else {
            var avgeConsx100 = 0.0
            var avgeCons = 0.0
            var avgeDistancexLiter = 0.0
            var avgeDistancexRefuel = 0.0
            
            for rawTrip in dictResults.values {
                if let trip = Tools.decodeTripFromArray(rawTrip) {
                    avgeDistancexRefuel = avgeDistancexRefuel + trip.AvgeDistanceRefueling
                    avgeConsx100 = avgeConsx100 + trip.AvgeConsumptionx100
                    avgeCons = avgeCons + trip.AvgeConsumption
                    avgeDistancexLiter = avgeDistancexLiter + trip.AvgeDistancePerLitre
                }
            }
            
            avgeDistancexRefuel = avgeDistancexRefuel / Double(dictResults.values.count)
            avgeConsx100 = avgeConsx100 / Double(dictResults.values.count)
            avgeCons = avgeCons / Double(dictResults.values.count)
            avgeDistancexLiter = avgeDistancexLiter / Double(dictResults.values.count)
            
            //passem a updatejar la BD
            var objects = [Any]()
            var strError = ""
            objects.append(avgeCons)
            objects.append(avgeConsx100)
            objects.append(avgeDistancexRefuel)
            objects.append(avgeDistancexLiter)
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Vehicles", withColumnNames: ["AvgeConsumptionSingle", "AvgeConsumptionX100", "AvgeKMxDeposit", "AvgeDistancePerLitre"], andValues: objects, withCondition: "_rowid_ = \(vehicleID)")
            
            if(!bSuccess){
                //There was a problem saving the changes for this Vehicle
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorsavingchangesVehicle"), subtitle: strError , style: .danger)
                banner.show()
            }
        }
    }
    func getAvgeConsumptionForVehicleID(_ vehicleID: Int) -> Double {
        var bSuccess = false
        var strError = ""
        var dictResults = Dictionary<Int,[Any?]>()
        var avgeConsumption = 0.0
        
        (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT AvgeConsumptionX100  FROM Vehicles WHERE _rowid_ = \(vehicleID)", forTypes: ["Double"])
        
        if(!bSuccess) {
            //Error occurred while retrieving Vehicle average consumption values
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorRetrievingavgeValues"), subtitle: strError , style: .danger)
            banner.show()
        } else {
            if(dictResults.values.count == 1) {
                for vals in dictResults.values {
                    if let value = vals[0] as? Double {
                        avgeConsumption = value
                    }
                }
            }
        }
        return avgeConsumption
    }
    // MARK: *********************** IMAGE FUNCTIONS ****************
    func openCamera()
    {
        if UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.camera)
        {
            self._imagePicker.sourceType = UIImagePickerController.SourceType.camera
            self.present(self._imagePicker, animated: true, completion: nil)
        }
        else {
            //Atención! - Este dispositivo no tiene cámara!
            let alertWarning1 = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Attention"), message: Translations.sharedInstance.getPrompt4Key("General_No camera"), preferredStyle: .alert)
            
            self.present(alertWarning1, animated: true, completion: nil)
        }
    }
    func openGallary()
    {
        if UIImagePickerController.isSourceTypeAvailable(UIImagePickerController.SourceType.photoLibrary)
        {
            self._imagePicker.sourceType = UIImagePickerController.SourceType.photoLibrary
            self.present(self._imagePicker, animated: true, completion: nil)
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        _imagePicker.dismiss(animated: true, completion: nil)
        
        //Usar Imagen Seleccionada? - Desea utilizar la imagen seleccionada como imagen para su Viaje?
        let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_useSelectedImage"), message: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_useSelectedImageDetail"), preferredStyle: .actionSheet)
        
        //Si - Reemplazar actual
        let useImage = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_yesreplacecurrent"), style: .destructive, handler: { (alert) in
           
            self.imageTripPicture.image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
            
            self._currentTrip?.TripImagePath = "Trips/\(self._currentTrip?.TripName.replacingOccurrences(of: "/", with: "").replacingOccurrences(of: "?", with: "").replacingOccurrences(of: "*", with: "*").replacingOccurrences(of: "\\", with: "").replacingOccurrences(of: "\"", with: "") ?? "trip")\(Date().day())\(Date().hour())\(Date().minute())\(Date().second()).jpg"
            Tools.saveImageToLocalPath((self._currentTrip?.TripImagePath)!, withImage: self.imageTripPicture.image!, andCompressionFactor: 0, andResizeWithWidth: -1)
            
            //UPDATEJEM BD
            var objects = [Any]()
            var strError = ""
            var bSuccess = false
            objects.append(self._currentTrip!.TripImagePath)
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["ImagePath"], andValues: objects, withCondition: "_rowid_ = \(self._currentTrip!.ID)")
            
            if(!bSuccess){
               //There was a problem saving the changes for this Trip, please try again.
                Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_errorsavingchanges")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
            
            //guardem la imatge a la library de l'iphone
            if(self._fromCamera) {
                UIImageWriteToSavedPhotosAlbum(self.imageTripPicture.image!, self,#selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
            }
        })
       
        //Cancel
        let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
        }
        
        ac.addAction(useImage)
        ac.addAction(cancel)
        
        ac.popoverPresentationController?.sourceView=self.view
        ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
        ac.popoverPresentationController?.permittedArrowDirections=[]
        
        self.present(ac, animated: true, completion: nil)
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            // we got back an error!
            print("Error saving image to Photo library: \(error.localizedDescription)")
        } else {
           // showAlertWith(title: "Saved!", message: "Your image has been saved to your photos.")
        }
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        if(segue.identifier == "segueAddExpense") {
            if let vc = segue.destination as? AddExpenseViewController {
                vc._currentTrip = self._currentTrip
                vc._bModification = false
            }
        } else if (segue.identifier == "segueShowExpenses") {
            if let vc = segue.destination as? ExpensesViewController {
                vc._currentTrip = self._currentTrip
            }
        } else if (segue.identifier == "segueShowLocations") {
            if let vc = segue.destination as? TripLocationsViewController {
                //vc._currentTrip = self._currentTrip
                vc._expenses = self._expenses
            }
        }
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "segueShowLocations" {
            if(_expenses.count == 0) {
                //Attention! / This Trip has no expenses yet, there are no locations to show
                let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("General_Attention"), subtitle: Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_noLocationsToShow") , style: .warning)
                banner.duration = 5
                banner.show()
                return false
            } else {
                return true
            }
        } else {
            return true
        }
    }
}
