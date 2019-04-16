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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "Trip Summary"
        
        let editButton: UIBarButtonItem = UIBarButtonItem.init(title: "Edit Trip", style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.editButtonClicked(_:)))

        self.navigationItem.rightBarButtonItem = editButton
        
        _imagePicker =  UIImagePickerController()
        _imagePicker.delegate = self
        _imagePicker.sourceType = .photoLibrary
        
        loadLabels()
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
                self.labelVehicleValue.text = "Vehicle Not Found"
            }
            
            calculateExpensesForTrip(trip)
        }
    }
    
    @IBAction func imageTapped(_ sender: UITapGestureRecognizer)
    {
        //Seleccionar Imagen - Elegir fuente de la imagen. \nSe recomienda utilizar imagenes en formato apaisado
        let ac = UIAlertController(title: "Select Image", message: "Choose image source", preferredStyle: .actionSheet)
        
        //Ampliar Imagen
        let zoom = UIAlertAction(title: "Zoom In", style: .destructive, handler: { (alert) in
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "sceneImageZoom") as! ImageZoomViewController
            
            popOverVC._image2Use = self.imageTripPicture.image
            self.addChild(popOverVC)
            popOverVC.view.frame = self.view.frame
            self.view.addSubview(popOverVC.view)
            popOverVC.didMove(toParent: self)
        })
        
        //Cámara
        let camera = UIAlertAction(title: "Camera", style: .default, handler: { (alert) in
            self.openCamera()
        })
        //Galería
        let gallery = UIAlertAction(title: "Gallery", style: .default) { (alert) in
            self.openGallary()
        }
        //Cancel
        let cancel = UIAlertAction(title: "Cancel", style: .cancel) { (alert) in
            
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
    
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        request.testDevices = [Config.GoogleAddsTestDevice,kGADSimulatorID]
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/7597041694"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    func loadLabels() {
        self.labelAvgeConsumptionX100.text = "Avge. Consumption (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false))):"
        self.labelAvgeConsumptionSingle.text = "Avge. Consumption (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: true))):"
        self.labelDistancexLiter.text = "Avge. Distance (\(Config.sharedInstance.getDistanceUnit())/\(Config.sharedInstance.getVolumeUnit())):"
        self.labelDistancexRefueling.text = "Avge. Distance x Refueling (\(Config.sharedInstance.getDistanceUnit())):"
    }
    
    @objc func editButtonClicked(_ sender: AnyObject){
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneNewTrip") as! AddTripViewController
        vc._trip2Modify = self._currentTrip
        vc._bModification = true
        vc._vcCurrentTrip = self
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
        _expenses.removeAll()
        
        var bSuccess = false
        var strError = ""
        var dictResults = Dictionary<Int,[Any?]>()
        
        (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID)", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while retrieving Expenses", subtitle: strError , style: .warning)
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
        
        updatedTrip.TotalDistance = (dMaxOdometer - trip.OdometerStart) > 0 ? (dMaxOdometer - trip.OdometerStart) : 0
        updatedTrip.TotalMoney = dTotalPetrol + dTotalOthers + dTotalFood + dTotalAccomodation + dTotalTolls + dTotalTransport
        
        self.labelOdometerValue.text = "\((updatedTrip.OdometerStart*1000).rounded()/1000)"
        self.labelTotalDistanceValue.text = "\((updatedTrip.TotalDistance*1000).rounded()/1000)"
        self.labelTotalSpentValue.text = "\((updatedTrip.TotalMoney*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        self.labelPetrolValue.text = "\((dTotalPetrol*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        self.labelTollsValue.text = "\((dTotalTolls*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        self.labelAccomodationValue.text = "\((dTotalAccomodation*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        self.labelFoodValue.text = "\((dTotalFood*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        self.labelOthersValue.text = "\((dTotalOthers*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
         self.labelTransportValue.text = "\((dTotalTransport*100).rounded()/100) \(Config.sharedInstance.currencyUnit)"
        
        //ara calculem els consums
        if(petrolExpenses.count > 0) {
            var avgeConsx100 = 0.0
            var avgeCons = 0.0
            var avgeDistancexLiter = 0.0
            var avgeDistancexRefuel = 0.0
            
            for expense in petrolExpenses {
                let distance = expense.OdometerEnd - (expense.OdometerStart + expense.Distance2Ignore)
                let liters = expense.ExpenseValue / expense.PricexLiter
                
                avgeDistancexRefuel = avgeDistancexRefuel + (distance)
                avgeConsx100 = avgeConsx100 + (liters*100/distance)
                avgeCons = avgeCons + (liters/distance)
                avgeDistancexLiter = avgeDistancexLiter + (distance/liters)
            }
            avgeDistancexRefuel = avgeDistancexRefuel / Double(petrolExpenses.count)
            avgeConsx100 = avgeConsx100 / Double(petrolExpenses.count)
            avgeCons = avgeCons / Double(petrolExpenses.count)
            avgeDistancexLiter = avgeDistancexLiter / Double(petrolExpenses.count)
            
            updatedTrip.AvgeConsumption = avgeCons
            updatedTrip.AvgeConsumptionx100 = avgeConsx100
            updatedTrip.AvgeDistancePerLitre = avgeDistancexLiter
            updatedTrip.AvgeDistanceRefueling = avgeDistancexRefuel
            
            self.labelAvgeConsumptionX100Value.text = "\((updatedTrip.AvgeConsumptionx100*100).rounded()/100)"
            self.labelAvgeConsumptionSingleValue.text = "\((updatedTrip.AvgeConsumption*100).rounded()/100)"
            self.labelDistancexLiterValue.text = "\((updatedTrip.AvgeDistancePerLitre*100).rounded()/100)"
            self.labelDistancexRefuelingValue.text = "\((updatedTrip.AvgeDistanceRefueling*100).rounded()/100)"
            
            calculateConsumesForVehicleID(updatedTrip.VehicleID)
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
            Tools.alertPopUpWithMessage("There was a problem saving the changes for this Trip: \(strError). Please try again", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
        } else {
            self._currentTrip = updatedTrip
        }
        
        //Després els valors del vehicle en us (en cas de que no sigui un dels estàndards
        if((updatedTrip.OdometerStart + updatedTrip.TotalDistance) > updatedTrip.OdometerStart && updatedTrip.VehicleID > 4) {
            objects.removeAll()
            objects.append(updatedTrip.OdometerStart + updatedTrip.TotalDistance)
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Vehicles", withColumnNames: ["Odometer"], andValues: objects, withCondition: "_rowid_ = \(updatedTrip.VehicleID)")
            
            if(!bSuccess){
                Tools.alertPopUpWithMessage("There was a problem updating the Odometer for this Vehicle: \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
        }
    }
    
    func calculateConsumesForVehicleID(_ vehicleID:Int) {
        var bSuccess = false
        var strError = ""
        var dictResults = Dictionary<Int,[Any?]>()
        
        (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart FROM Trips WHERE VehicleID = \(vehicleID)", forTypes: ["Int64","String","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while calculating Vehicle average values", subtitle: strError , style: .danger)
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
                let banner = NotificationBanner(title: "There was a problem saving the changes for this Vehicle", subtitle: strError , style: .danger)
                banner.show()
            }
        }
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
            let alertWarning1 = UIAlertController(title: "Attention!", message: "This device doesnt have a camera!", preferredStyle: .alert)
            
            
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
        let ac = UIAlertController(title: "Use Selected Image?", message: "Do you want to use theselected image for your Trip?", preferredStyle: .actionSheet)
        
        //Si - Reemplazar actual
        let useImage = UIAlertAction(title: "Yes - Replace current", style: .destructive, handler: { (alert) in
           
            self.imageTripPicture.image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
            
            self._currentTrip?.TripImagePath = "Trips/\(self._currentTrip?.TripName ?? "trip")\(Date().day())\(Date().hour())\(Date().minute())\(Date().second()).jpg"
            Tools.saveImageToLocalPath((self._currentTrip?.TripImagePath)!, withImage: self.imageTripPicture.image!, andCompressionFactor: 0, andResizeWithWidth: -1)
            
            //UPDATEJEM BD
            var objects = [Any]()
            var strError = ""
            var bSuccess = false
            objects.append(self._currentTrip!.TripImagePath)
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["ImagePath"], andValues: objects, withCondition: "_rowid_ = \(self._currentTrip!.ID)")
            
            if(!bSuccess){
                Tools.alertPopUpWithMessage("There was a problem saving the changes for this Trip: \(strError). Please try again", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
        })
       
        //Cancel
        let cancel = UIAlertAction(title: "Cancel", style: .cancel) { (alert) in
        }
        
        ac.addAction(useImage)
        ac.addAction(cancel)
        
        ac.popoverPresentationController?.sourceView=self.view
        ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
        ac.popoverPresentationController?.permittedArrowDirections=[]
        
        self.present(ac, animated: true, completion: nil)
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
                let banner = NotificationBanner(title: "Attention!", subtitle: "This Trip has no expenses yet, there are no locations to show" , style: .warning)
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
