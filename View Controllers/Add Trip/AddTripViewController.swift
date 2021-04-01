//
//  AddTripViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 02.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift

class AddTripViewController: UIViewController,UINavigationControllerDelegate,UITextFieldDelegate,UITableViewDelegate, UITableViewDataSource {
    
    var _bAllowComeBack = false
    var _bModification = false
    var _bChangesSaved = false
    var _vehicleSelected: Vehicle?
    var _dictVehicles = Dictionary<Int,[Any?]>()
    var _startDate = Date()
    var _trip2Modify: Trip?
    var _vcCurrentTrip: CurrentTripViewController?
    var _bTrip4ExportedExpenses = false
    var _vcTrips: TripsViewController?
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var textTripName: UITextField!
    @IBOutlet var textOdometerStart: UITextField!
    @IBOutlet var textTripDescription: UITextView!
    @IBOutlet var tableVehicles: UITableView!
    @IBOutlet var switchCurrentTrip: UISwitch!
    @IBOutlet var labelDateValue: UILabel!
    @IBOutlet var labelTripName: UILabel!
    @IBOutlet var labelOdometer: UILabel!
    @IBOutlet var labelSetAsCurrentTrip: UILabel!
    @IBOutlet var labelStartDate: UILabel!
    @IBOutlet var labelTripDescription: UILabel!
    @IBOutlet var labelVehicle2use: UILabel!
    @IBOutlet var labelFuelTankLevel: UILabel!
    @IBOutlet var segmentControlFuelTankLevel: UISegmentedControl!
    @IBOutlet var labelOdometerEnd: UILabel!
    @IBOutlet var textOdometerEnd: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        textOdometerStart.delegate = self
        textTripName.delegate = self
        
        //let saveButton: UIBarButtonItem = UIBarButtonItem.init(title: Translations.sharedInstance.getPrompt4Key("General_Save"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
        let saveButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Save.png"),style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
        self.navigationItem.rightBarButtonItem = saveButton
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
       loadPrompts()
        
        textTripName.delegate = self
        textOdometerStart.delegate = self
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        self.labelDateValue.text = _startDate.today2StringNoTime()
        
        tableVehicles.delegate=self
        tableVehicles.dataSource=self
        
        loadVehicles()
        
        if(_bModification)
        {
            //volem modificar un trip, passem a mostrar-lo
            if let trip = self._trip2Modify {
                //we are modifying / viewing an existing trip
                self.textTripName.text=trip.TripName
                self.textOdometerStart.text = "\((trip.OdometerStart*1000).rounded()/1000)" //String.localizedStringWithFormat("%.3f", vehicle.Odometer)
                self.textOdometerEnd.text = "\((trip.OdometerEnd*1000).rounded()/1000)"
                self.switchCurrentTrip.isOn = trip.DefaultTrip
                self._startDate = trip.TripStartDate
                self.labelDateValue.text = self._startDate.today2StringNoTime()
                self.textTripDescription.text=trip.TripDescription
                
                segmentControlFuelTankLevel.selectedSegmentIndex = trip.FuelTankLevel
                
                for i in 0 ..<  _dictVehicles.values.count {
                    if let vehicle = Tools.decodeVehicleFromArray(_dictVehicles[i]!) {
                        if(vehicle.ID == trip.VehicleID) {
                            self._vehicleSelected = vehicle
                            break
                        }
                    }
                }
                
                if(_vehicleSelected?.ID ?? 0 > 4) {
                    labelFuelTankLevel.isEnabled = true
                    segmentControlFuelTankLevel.isEnabled = true
                } else {
                    labelFuelTankLevel.isEnabled = false
                    segmentControlFuelTankLevel.isEnabled = false
                }
            }
        }
        
        tableVehicles.reloadData()
    }
    
    override func shouldPopOnBackButton() -> Bool
    {
        if(self.formIsModified())
        {
            if(!_bChangesSaved)
            {
                //Viaje no guardado! - Los cambios efectuados a este viaje no han sido guardados, està segur@ de querer descartar los cambios?
                let ac = UIAlertController(title:Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripnotsaved"), message: Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripnotsaveddetail"), preferredStyle: .actionSheet)
                
                //Descartar Cambios
                let descartar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Discard changes"), style: .destructive, handler: { (alert) in
                    self._bAllowComeBack = true
                    self.navigationController?.popViewController(animated: true)
                })
                
                //Cancelar
                let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
                    self._bAllowComeBack = false
                }
                
                ac.addAction(descartar)
                ac.addAction(cancel)
                
                ac.popoverPresentationController?.sourceView=self.view
                ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
                ac.popoverPresentationController?.permittedArrowDirections=[]
                
                self.present(ac, animated: true, completion: nil)
            }
        }
        else
        {
            self._bAllowComeBack=true
        }
        
        return _bAllowComeBack
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField)
    {
        textField.selectAll(nil)//si no ponemos nil, se selecciona todo el texto y muestra el menú de copy/paste...
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        if(self._bModification){
            self.title = Translations.sharedInstance.getPrompt4Key("AddTripViewController_titleModif")
        } else {
            self.title = Translations.sharedInstance.getPrompt4Key("AddTripViewController_title")
        }

        labelTripName.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripname")
        labelOdometer.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_odometer start")
        labelOdometerEnd.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_odometer end")
        labelSetAsCurrentTrip.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_setascurrenttrip")
        labelStartDate.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_startDate")
        labelTripDescription.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_tripdescription")
        labelVehicle2use.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_vehicle2use")
        labelFuelTankLevel.text = Translations.sharedInstance.getPrompt4Key("AddTripViewController_fuelLevel")
//        segmentControlFuelTankLevel.setTitle(Translations.sharedInstance.getPrompt4Key("AddTripViewController_fuelFull"), forSegmentAt: 1)
//        segmentControlFuelTankLevel.setTitle(Translations.sharedInstance.getPrompt4Key("AddTripViewController_fuelEmpty"), forSegmentAt: 0)
        
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/7339071148"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    func formIsModified() -> Bool
    {
        if(!_bModification)
        {
            if(textTripName.text != "" || textOdometerStart.text != "" || textOdometerEnd.text != "" || textTripDescription.text != "" || _vehicleSelected != nil || segmentControlFuelTankLevel.selectedSegmentIndex != 1)
            {
                return true
            }
            else
            {
                return false
            }
        }
        else
        {
            //estàvem modificant / mirant un Trip
            if let trip = _trip2Modify
            {
                if(trip.TripName == textTripName.text && "\((trip.OdometerStart*1000).rounded()/1000)" == textOdometerStart.text && "\((trip.OdometerEnd*1000).rounded()/1000)" == textOdometerEnd.text && trip.TripDescription == textTripDescription.text && trip.TripStartDate == _startDate && trip.DefaultTrip == switchCurrentTrip.isOn && trip.VehicleID == _vehicleSelected?.ID && trip.FuelTankLevel == segmentControlFuelTankLevel.selectedSegmentIndex)
                {
                    return false
                }
                else
                {
                    return true
                }
            }
            else
            {
                return true
            }
        }
    }
    
    @objc func saveButtonClicked(_ sender: AnyObject)
    {
        view.endEditing(true)
        
        if(_bModification)
        {
            if _trip2Modify != nil
            {
                //volem desar els canvis a un trip ja existent
                //Modificar viaje - Está segur@ de querer modificar los datos de este viaje? Los cambios no se podrán deshacer
                let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Question"), message:  Translations.sharedInstance.getPrompt4Key("AddTripViewController_modifytripdetail"), preferredStyle: .actionSheet)

                //Guardar cambios
                let descartar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Save changes"), style: .default, handler: { (alert) in

                    if(self.saveTrip())
                    {
                        self._bChangesSaved = true
                        self._bAllowComeBack = true
                        if let vc = self._vcCurrentTrip {
                            vc._currentTrip = self._trip2Modify
                        }
                        self.navigationController?.popViewController(animated: true)
                    }
                    else
                    {
                        //No se han podido guardar los datos de este viaje en la base de datos, inténtelo más tarde!
                        let ac2 = UIAlertController(title: "ERROR!", message: Translations.sharedInstance.getPrompt4Key("AddTripViewController_errorsavingtrip"), preferredStyle: .actionSheet)
                        ac2.popoverPresentationController?.sourceView=self.view
                        ac2.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
                        ac2.popoverPresentationController?.permittedArrowDirections=[]
                        self.present(ac2, animated: true, completion: nil)
                    }
                })

                //Cancelar
                let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
                    self._bAllowComeBack = false
                }

                ac.addAction(descartar)
                ac.addAction(cancel)

                ac.popoverPresentationController?.sourceView=self.view
                ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
                ac.popoverPresentationController?.permittedArrowDirections=[]

                self.present(ac, animated: true, completion: nil)
            }
        }
        else
        {
            //volem afegir un trip nou a la BD
            view.endEditing(true)
            var bSuccess = true
            if let vehicle = _vehicleSelected {
                if(vehicle.ID > 4) {
                    //we have a custom vehicle, we need an odometer value
                    if((textOdometerStart.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") || textTripName.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") {
                        //No puede añadirse un Trip vacío
                        Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddTripViewController_addfieldtocreatetrip1"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                        bSuccess = false
                    }
                } else {
                    //we have a default vehicle we dont need an odometer value
                    if( textTripName.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") {
                        //No puede añadirse un Trip vacío
                        Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddTripViewController_addfieldtocreatetrip2"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                        bSuccess = false
                    }
                }
            } else {
                //Please select a Vehicle to be able to create a Trip
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddTripViewController_addfieldtocreatetrip3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                bSuccess = false
            }
            
            if(bSuccess){
                if(self.saveTrip()){
                    self._bChangesSaved = true
                    self._bAllowComeBack = true
                    
                    if(_bTrip4ExportedExpenses){
                        //hem creat un nou Viatge per afegir un nou fitxer de despeses enviat per airdrop, informem del tripID a fer servir per importar totes les despeses
                        if (_vcTrips != nil){
                            _vcTrips?._iTripID2ImportExpenses = Tools.getLastTripID()
                        }
                    }
                    
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    func saveTrip() -> Bool
    {
        var bSuccess=false
        
        if(_bModification)
        {
            if _trip2Modify != nil
            {
                _trip2Modify?.OdometerStart = Double(textOdometerStart.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerStart.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _trip2Modify?.OdometerEnd = Double(textOdometerEnd.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerEnd.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _trip2Modify?.TripName = textTripName.text!
                _trip2Modify?.TripStartDate = _startDate
                _trip2Modify?.TripDescription = self.textTripDescription.text!
                _trip2Modify?.VehicleID = _vehicleSelected!.ID
                _trip2Modify?.DefaultTrip = self.switchCurrentTrip.isOn
                _trip2Modify?.FuelTankLevel = self.segmentControlFuelTankLevel.selectedSegmentIndex

                //UPDATEJEM BD
                var objects = [Any]()
                var strError = ""
                objects.append(_trip2Modify!.TripName)
                objects.append(_trip2Modify!.OdometerStart)
                objects.append(_trip2Modify!.OdometerEnd)
                objects.append(_trip2Modify!.TripStartDate)
                objects.append(_trip2Modify!.TripDescription)
                objects.append(_trip2Modify!.VehicleID)
                objects.append(_trip2Modify!.DefaultTrip)
                objects.append(_trip2Modify!.FuelTankLevel)
                
                if(_trip2Modify!.DefaultTrip) {
                    //hem de possar a false tots els altres possibles default Trips
                    (bSuccess,strError) = allTripsToFalseDefault()
                    
                    if(!bSuccess){
                        //There was a problem modifying the default trip values
                        Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_errormodifyingstandardvalues")) \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                    }
                }

                (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["TripName","OdometerStart","OdometerEnd","DateStart","TripDescription","VehicleID","DefaultTrip", "FuelTankLevel"], andValues: objects, withCondition: "_rowid_ = \(_trip2Modify!.ID)")

                if(!bSuccess){
                    //There was a problem saving the changes for this Trip: \(strError). Please try again
                    Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_errorsavingtrip")) \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                }
            }
        }
        else
        {
            // estem afegint un Viatge nou a la llista
            var trip = Trip()
            
            trip.TripName = textTripName.text!
            trip.OdometerStart = Double(textOdometerStart.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerStart.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
            trip.OdometerEnd = Double(textOdometerEnd.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerEnd.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
            trip.TripStartDate = _startDate
            trip.TripDescription = self.textTripDescription.text!
            trip.VehicleID = _vehicleSelected!.ID
            
            if(_bTrip4ExportedExpenses) {
                trip.DefaultTrip = false
            } else {
                trip.DefaultTrip = self.switchCurrentTrip.isOn
            }
            trip.FuelTankLevel = self.segmentControlFuelTankLevel.selectedSegmentIndex
            
            //Afegim el vehicle a la BBDD
            var objects = [Any]()
            var strError = ""
            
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
            
            if(trip.DefaultTrip) {
                //hem de possar a false tots els altres possibles default Trips
                (bSuccess,strError) = allTripsToFalseDefault()
                
                if(!bSuccess){
                    //There was a problem modifying the default trip values
                    Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_errormodifyingstandardvalues")) \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                }
            }
            
            (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("Trips", withColumnNames: "TripName, OdometerStart, OdometerEnd, TotalDistance, TripDescription, AvgeConsumptionSingle, AvgeConsumptionX100, ImagePath, AvgeKMxDeposit, AvgeDistancePerLitre, DefaultTrip, VehicleID, TotalMoney, DateStart, FuelTankLevel", andValues: objects)
            
            if(!bSuccess) {
                Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddTripViewController_errorsavingtrip")) \(strError).", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
            return bSuccess
        }
        return bSuccess
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
    
    
    /// Possem a false tots els trips de la BD ja que el actual serà el default
    ///
    /// - Returns: True -> succes a la operació, False -> ha passat quelcom, retornem l'error
    func allTripsToFalseDefault() -> (Bool,String) {
        var objects = [Any]()
        objects.append(false)
        
        return SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["DefaultTrip"], andValues: objects, withCondition: "")
    }
    
    // MARK: ******************** VEHICLES TABLE/ OPERATIONS *******************
    func loadVehicles() {
        var bSuccess = false
        var strError = ""
        _dictVehicles.removeAll()
        
        (_dictVehicles, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_,VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre, DefaultVehicle FROM VEHICLES ORDER BY DefaultVehicle ASC,VehicleName ASC", forTypes: ["Int64","String","Double","Double","Double","String","Double","Double","Int"])
        
        if(!bSuccess) {
            //Error retrieving Vehicles
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("AddTripViewController_errorretrievingvehivles"), subtitle: strError , style: .danger)
            banner.show()
        }
    }
    
    // MARK: ************* Table View Delegates ****************
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return _dictVehicles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell =  tableView.dequeueReusableCell(withIdentifier: "cellVehicle2", for: indexPath) as! VehicleTableViewCell
        
        if let vehicle = Tools.decodeVehicleFromArray(_dictVehicles[indexPath.row]!) {
            cell.labelVehicleName.text = vehicle.VehicleName
            if(vehicle.DefaultVehicle) {
                cell.labelOdometer.text = ""
                cell.labelConsumption.text = ""
            } else {
                cell.labelOdometer.text = "\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_odometer")) \((vehicle.Odometer*1000).rounded()/1000) \(Config.sharedInstance.getDistanceUnit())"
                cell.labelConsumption.text = "\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_average")) \((vehicle.AvgeConsumptionx100*1000).rounded()/1000) \(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false))"
            }
            
            if(vehicle.ID == _vehicleSelected?.ID) {
                cell.accessoryType = UITableViewCell.AccessoryType.checkmark
            } else {
                cell.accessoryType = UITableViewCell.AccessoryType.none
            }
            
            //Picture
            if(Tools.checkIfFileExistsAtDocumentsPath(vehicle.VehicleImagePath))
            {
                cell.imageVehiclePicture.image = Tools.getLocalImageWithPath(vehicle.VehicleImagePath)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        _vehicleSelected = nil
        _vehicleSelected = Tools.decodeVehicleFromArray(_dictVehicles[indexPath.row]!)
        
        if(_vehicleSelected?.ID ?? 0 > 4) {
            labelFuelTankLevel.isEnabled = true
            segmentControlFuelTankLevel.isEnabled = true
        } else {
            labelFuelTankLevel.isEnabled = false
            segmentControlFuelTankLevel.isEnabled = false
        }
        /*
        if(tableView.cellForRow(at: indexPath)?.accessoryType == UITableViewCell.AccessoryType.checkmark) {
            tableView.cellForRow(at: indexPath)?.accessoryType = UITableViewCell.AccessoryType.none
        } else {
            tableView.cellForRow(at: indexPath)?.accessoryType = UITableViewCell.AccessoryType.checkmark
        }*/
        tableVehicles.reloadData()
    }
    
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        if(segue.identifier == "segueSelectDate") {
            if let vc = segue.destination as? SelectDateViewController {
                
                vc._vcAddTrip = self
                vc._vcCurrentTrip = self._vcCurrentTrip
                vc._trip2Modify = self._trip2Modify
                vc._dateCaller = .EDIT_TRIP
            }
        }
    }
    

}
