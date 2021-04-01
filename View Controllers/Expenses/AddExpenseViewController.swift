//
//  AddExpenseViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 05.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift
import CoreLocation

class AddExpenseViewController: UIViewController,UIImagePickerControllerDelegate,UINavigationControllerDelegate,UITextFieldDelegate,LocationManagerDelegate {
    
    //let _locationManager = LocationManager()
    var _bPictureChanged = false
    var _bAllowComeBack = false
    var _bModification = false
    var _bChangesSaved = false
    var _imagePicker: UIImagePickerController!
    var _currentTrip: Trip?
    var _selectedDate = Date()
    var _expense2Modif: Expense?
    var _selectedCurrency = Config.sharedInstance.currencySymbol
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var segmentExpenseTypes: UISegmentedControl!
    @IBOutlet var textExpenseDescription: UITextField!
    @IBOutlet var labelExpenseDate: UILabel!
    @IBOutlet var textExpenseValue: UITextField!
    @IBOutlet var labelExpenseDateInfo: UILabel!
    @IBOutlet var labelLocation1: UILabel!
    @IBOutlet var buttonDetectLocation1: UIButton!
    @IBOutlet var textLocation1: UITextField!
    @IBOutlet var labelPricexLiter: UILabel!
    @IBOutlet var textPricexLiterValue: UITextField!
    @IBOutlet var textOdometerValue: UITextField!
    @IBOutlet var textDistance2Ignore: UITextField!
    @IBOutlet var labelLocation2: UILabel!
    @IBOutlet var buttonDetectLocation2: UIButton!
    @IBOutlet var textLocation2: UITextField!
    @IBOutlet var textComments: UITextView!
    @IBOutlet var imageExpensePicture: UIImageView!
    @IBOutlet var layoutConstraintTopText: NSLayoutConstraint!
    @IBOutlet var labelOdometer: UILabel!
    @IBOutlet var labelDistance2Ignore: UILabel!
    @IBOutlet var labelDescription: UILabel!
    @IBOutlet var labelSpent: UILabel!
    @IBOutlet var labelComments: UILabel!
    @IBOutlet var buttonCurrencySymbol: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        let saveButton: UIBarButtonItem = UIBarButtonItem.init(title: Translations.sharedInstance.getPrompt4Key("General_Save"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
        
        if(!_bModification){
            let saveButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Save.png"),style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))

            self.navigationItem.rightBarButtonItem = saveButton
        } else {
            let shareButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Send.png"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.exportButtonClicked(_:)))
            let saveButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Save.png"),style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
            
            self.navigationItem.rightBarButtonItems = [shareButton, saveButton]
        }
        _imagePicker =  UIImagePickerController()
        _imagePicker.delegate = self
        _imagePicker.sourceType = .photoLibrary
        
        if(_bModification)
        {
            //volem modificar una despesa, passem a mostrar-la
            if let expense = self._expense2Modif {
                //we are modifying / viewing an existing expense
                self.textExpenseDescription.text=expense.ExpenseDescription
                if(Config.sharedInstance.dateFormat == .METRIC) {
                    self.labelExpenseDate.text = expense.ExpenseDate.today2StringNoTime()
                } else {
                   self.labelExpenseDate.text = expense.ExpenseDate.today2StringNoTime2()
                }
                self._selectedDate = expense.ExpenseDate
                self.textLocation1.text=expense.Location1
                self.textLocation2.text=expense.Location2
                self.textComments.text=expense.Comments
                self.textExpenseValue.text = "\((expense.ExpenseValue*100).rounded()/100)"
                self.textPricexLiterValue.text = "\((expense.PricexLiter*1000).rounded()/1000)"
                self.textOdometerValue.text = "\((expense.OdometerEnd*1000).rounded()/1000)"
                self.textDistance2Ignore.text = "\((expense.Distance2Ignore*1000).rounded()/1000)"
                self.buttonCurrencySymbol.setTitle(expense.CurrencyUsed, for: .normal)
                self._selectedCurrency = expense.CurrencyUsed
                
                switch expense.ExpenseType {
                case .ACCOMODATION:
                    segmentExpenseTypes.selectedSegmentIndex = 2
                case .FOOD:
                    segmentExpenseTypes.selectedSegmentIndex = 4
                case .OTHERS:
                    segmentExpenseTypes.selectedSegmentIndex = 5
                case .PETROL:
                    segmentExpenseTypes.selectedSegmentIndex = 0
                case .TOLLS:
                    segmentExpenseTypes.selectedSegmentIndex = 1
                case .TRANSPORT:
                    segmentExpenseTypes.selectedSegmentIndex = 3
                }
                segmentExpenseTypes_ValueChanged(segmentExpenseTypes!)
                if(Tools.checkIfFileExistsAtDocumentsPath(expense.ExpenseImagePath))  {
                    imageExpensePicture.image = Tools.getLocalImageWithPath(expense.ExpenseImagePath)
                }
            }
        } else {
            //we need to know the odometer value of the vehicle used
            
            if(_currentTrip != nil){
                if let vehicle = Tools.getVehicleWithID(_currentTrip!.VehicleID) {
                    self.textOdometerValue.text = "\((vehicle.Odometer*1000).rounded()/1000)"
                }
            }
            self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        loadPrompts()
        
        textLocation1.delegate = self
        textLocation2.delegate = self
        textExpenseValue.delegate = self
        textOdometerValue.delegate = self
        textDistance2Ignore.delegate = self
        textPricexLiterValue.delegate = self
        textExpenseDescription.delegate = self
        
        if(Config.sharedInstance.dateFormat == .METRIC) {
            self.labelExpenseDate.text = _selectedDate.today2StringNoTime()
        } else {
            self.labelExpenseDate.text = _selectedDate.today2StringNoTime2()
        }
        
        self.buttonCurrencySymbol.setTitle(_selectedCurrency, for: .normal)
        
        Config.sharedInstance.locationManager.delegate = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Config.sharedInstance.locationManager.delegate = nil
    }
    
    override func shouldPopOnBackButton() -> Bool
    {
        if(self.formIsModified())
        {
            if(!_bChangesSaved)
            {
                //Gasto no guardado! - Los cambios efectuados a este Gasto no han sido guardados, està segur@ de querer descartar los cambios?
                let ac = UIAlertController(title:Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_expensenotsaved"), message: Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_expensenotsaveddetail"), preferredStyle: .actionSheet)
                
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
    // MARK: ******************** ACTIONS *************************
    @IBAction func segmentExpenseTypes_ValueChanged(_ sender: Any) {
        switch self.segmentExpenseTypes.selectedSegmentIndex {
        case 0:
            //Petrol
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = false
            textPricexLiterValue.isHidden = false
            labelOdometer.isHidden = false
            textOdometerValue.isHidden = false
            labelDistance2Ignore.isHidden = false
            textDistance2Ignore.isHidden = false
            self.layoutConstraintTopText.constant = 150
            self.view.layoutIfNeeded()
            
            //Location:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol")
            }
        case 1:
            //Tolls
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 15
            self.view.layoutIfNeeded()
            
            //Location:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls")
            }
        case 2:
            //Accomodation
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 15
            self.view.layoutIfNeeded()
            
            //Location:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation")
            }
        case 3:
            //Transport
            labelLocation2.isHidden = false
            textLocation2.isHidden = false
            buttonDetectLocation2.isHidden = false
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 60
            self.view.layoutIfNeeded()
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport")
            }
            //From:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_from")
            //To:
            labelLocation2.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_to")
        case 4:
            //Food
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 15
            self.view.layoutIfNeeded()
            
            //Location:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food")
            }
        case 5:
            //Others
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 15
            self.view.layoutIfNeeded()
            
            //Location:
            labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
            
            if(self.textExpenseDescription.text == "" || self.textIsDefault()) {
                self.textExpenseDescription.text = Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others")
            }
        default:
            labelLocation2.isHidden = true
            textLocation2.isHidden = true
            buttonDetectLocation2.isHidden = true
            labelPricexLiter.isHidden = true
            textPricexLiterValue.isHidden = true
            labelOdometer.isHidden = true
            textOdometerValue.isHidden = true
            labelDistance2Ignore.isHidden = true
            textDistance2Ignore.isHidden = true
            self.layoutConstraintTopText.constant = 15
            self.view.layoutIfNeeded()
        }
    }
        
    @IBAction func imageTapped(_ sender: UITapGestureRecognizer)
    {
        //Seleccionar Imagen - Elegir fuente de la imagen. \nSe recomienda utilizar imagenes en formato apaisado
        let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Select image"), message: Translations.sharedInstance.getPrompt4Key("General_Select image source"), preferredStyle: .actionSheet)
        
        //Ampliar Imagen
        let zoom = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Zoom in"), style: .destructive, handler: { (alert) in
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "sceneImageZoom") as! ImageZoomViewController
            
            popOverVC._image2Use = self.imageExpensePicture.image
            self.addChild(popOverVC)
            popOverVC.view.frame = self.view.frame
            self.view.addSubview(popOverVC.view)
            popOverVC.didMove(toParent: self)
        })
        
        //Cámara
        let camera = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Camera"), style: .default, handler: { (alert) in
            self.openCamera()
        })
        //Galería
        let gallery = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Gallery"), style: .default) { (alert) in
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
    
    @IBAction func buttonDetectLocation1_Clicked(_ sender: UIButton) {
        Config.sharedInstance.locationManager.getCurrentPlaceForLocation(.LOCATION1)        
    }
    @IBAction func buttonDetectLocation2_Clicked(_ sender: UIButton) {
        Config.sharedInstance.locationManager.getCurrentPlaceForLocation(.LOCATION2)
    }
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        if(self._bModification){
            self.title = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_titleModif")
        } else {
            self.title = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_title")
        }
         segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol"), forSegmentAt: 0)
        segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls"), forSegmentAt: 1)
        segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation"), forSegmentAt: 2)
        segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport"), forSegmentAt: 3)
        segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food"), forSegmentAt: 4)
        segmentExpenseTypes.setTitle(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others"), forSegmentAt: 5)
        labelDescription.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_description")
        labelExpenseDateInfo.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_expensedate")
        labelSpent.text = Translations.sharedInstance.getPrompt4Key("TripLocations_Spent") + ":"
        labelLocation1.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
        labelLocation2.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_location1")
        labelPricexLiter.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_pricexliter") + " " +  Config.sharedInstance.getVolumeUnit() + ":"
        labelOdometer.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_odometer")
        labelDistance2Ignore.text = Config.sharedInstance.getDistanceUnit() + " " + Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_km2ignore")
        labelComments.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_comments")
        buttonDetectLocation1.setTitle(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_detectlocation"), for: .normal)
        buttonDetectLocation2.setTitle(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_detectlocation"), for: .normal)
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/1052487096"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    func textIsDefault() -> Bool {
        if(textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol") || textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_Tolls") || textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation") || textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food") || textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport") || textExpenseDescription?.text == Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others")) {
            return true
        } else {
            return false
        }
    }
    
    /// Retornem el EXPENSE_TYPE que representa el segmentedControl actualment seleccionat
    ///
    /// - Returns: Valor EXPENSE_TYPE
    func expenseType() -> EXPENSE_TYPE {
        switch segmentExpenseTypes.selectedSegmentIndex {
        case 0:
            return .PETROL
        case 1:
            return .TOLLS
        case 2:
            return .ACCOMODATION
        case 3:
            return .TRANSPORT
        case 4:
            return .FOOD
        case 5:
            return .OTHERS
        default:
            return .OTHERS
        }
    }
    func formIsModified() -> Bool
    {
        if(!_bModification)
        {
            var strOdometer = "0"
            if(_currentTrip != nil){
                if let vehicle = Tools.getVehicleWithID(_currentTrip!.VehicleID) {
                    strOdometer = "\((vehicle.Odometer*1000).rounded()/1000)"
                }
            }
            
            if(!textIsDefault() || textOdometerValue.text != strOdometer || _bPictureChanged || textExpenseValue.text != "" || textLocation1.text != "" || textLocation2.text != "" ||  textPricexLiterValue.text != "" || textDistance2Ignore.text != "" || textComments.text != "" || segmentExpenseTypes.selectedSegmentIndex != 0 || _selectedDate.today2StringNoTime() != Date().today2StringNoTime() || buttonCurrencySymbol.title(for: .normal)! != Config.sharedInstance.currencySymbol)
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
            //estàvem modificant / mirant una Despesa en detall
            if let expense = _expense2Modif
            {
                if(textExpenseDescription.text == expense.ExpenseDescription && textOdometerValue.text == "\((expense.OdometerEnd*1000).rounded()/1000)" && !_bPictureChanged && textExpenseValue.text == "\((expense.ExpenseValue*100).rounded()/100)" && textLocation1.text == expense.Location1 && textLocation2.text == expense.Location2 &&  textPricexLiterValue.text == "\((expense.PricexLiter*1000).rounded()/1000)" && textDistance2Ignore.text == "\((expense.Distance2Ignore*1000).rounded()/1000)" && textComments.text == expense.Comments && expenseType() == expense.ExpenseType && _selectedDate.today2StringNoTime() == expense.ExpenseDate.today2StringNoTime() && buttonCurrencySymbol.title(for: .normal)! == expense.CurrencyUsed)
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
            if _expense2Modif != nil
            {
                //volem desar els canvis a una despesa ja existent
                //Modificar Gasto - Está segur@ de querer modificar los datos de este Gasto? Los cambios no se podrán deshacer
                let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Question"), message:  Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_modifyexpensedetail"), preferredStyle: .actionSheet)

                //Guardar cambios
                let descartar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Save changes"), style: .default, handler: { (alert) in

                    if(self.saveExpense())
                    {
                        self._bChangesSaved = true
                        self._bAllowComeBack = true
                        self.navigationController?.popViewController(animated: true)
                    }
                    else
                    {
                        //No se han podido guardar los datos de este gasto en la base de datos, inténtelo más tarde!
                        let ac2 = UIAlertController(title: "ERROR!", message: Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorsavingexpensedetail"), preferredStyle: .actionSheet)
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
            //volem afegir una nova Despesa a la BD
            view.endEditing(true)
            if(checkAllowSaveExpense()) {
                if let trip = _currentTrip{
                    if(expenseType() == .PETROL){
                        if((trip.OdometerStart+trip.TotalDistance) >= Double(textOdometerValue.text!.replacingOccurrences(of: ",", with: ".").numbers)! ) {
                            //The Odometer value cannot be smaller than the current Trip Odometer value
                            Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_odometertoolow"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                            return
                        }
                    }
                    if(self.saveExpense()) {
                        self._bChangesSaved = true
                        self._bAllowComeBack = true
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            }
        }
    }
    
    func checkAllowSaveExpense() -> Bool {
        switch segmentExpenseTypes.selectedSegmentIndex {
        case 0:
            //.PETROL
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textPricexLiterValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textOdometerValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name,Value,Price x / and odometer fields at least
                Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing1")) \(Config.sharedInstance.getVolumeUnit()) \(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing2"))", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        case 1:
            // .TOLLS
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        case 2:
            // .ACCOMODATION
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        case 3:
            // .TRANSPORT
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textLocation1.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" ) && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        case 4:
            // .FOOD
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        case 5:
            // .OTHERS
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        default:
            // .OTHERS
            if((textExpenseDescription.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textExpenseValue.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged) {
                //Please fill the Expense Name and Value fields at least
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorfieldsmissing3"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                return false
            } else {
                return true
            }
        }
    }
    
    func saveExpense() -> Bool
    {
        var bSuccess=false
        
        if(_bModification)
        {
            if _expense2Modif != nil
            {
                _expense2Modif?.ExpenseDescription = textExpenseDescription.text!
                _expense2Modif?.ExpenseType = expenseType()
                _expense2Modif?.ExpenseDate = _selectedDate
                _expense2Modif?.Comments = textComments.text!
                _expense2Modif?.Location1 = textLocation1.text!
                _expense2Modif?.Location2 = textLocation2.text!
                _expense2Modif?.PricexLiter =  Double(textPricexLiterValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textPricexLiterValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _expense2Modif?.OdometerEnd = Double(textOdometerValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _expense2Modif?.ExpenseValue = Double(textExpenseValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textExpenseValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _expense2Modif?.Distance2Ignore = Double(textDistance2Ignore.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textDistance2Ignore.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _expense2Modif?.CurrencyUsed = buttonCurrencySymbol.title(for: .normal)!

                if(_bPictureChanged)
                {
                    _expense2Modif?.ExpenseImagePath = "Expenses/\(_expense2Modif!.ExpenseDescription)\(Date().day())\(Date().hour())\(Date().minute())\(Date().second()).jpg"
                    Tools.saveImageToLocalPath((_expense2Modif?.ExpenseImagePath)!, withImage: imageExpensePicture.image!, andCompressionFactor: 0.5, andResizeWithWidth: 400)
                }

                //UPDATEJEM BD
                var objects = [Any]()
                var strError = ""
                objects.append(Tools.toStringFromExpenseType(_expense2Modif!.ExpenseType))
                objects.append(_expense2Modif!.ExpenseDescription)
                objects.append(_expense2Modif!.ExpenseDate)
                objects.append(_expense2Modif!.Comments)
                objects.append(_expense2Modif!.ExpenseImagePath)
                objects.append(_expense2Modif!.Location1)
                objects.append(_expense2Modif!.Location2)
                objects.append(_expense2Modif!.PricexLiter)
                objects.append(_expense2Modif!.OdometerEnd)
                objects.append(_expense2Modif!.ExpenseValue)
                objects.append(_expense2Modif!.Distance2Ignore)
                objects.append(_expense2Modif!.CurrencyUsed)

                (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Expenses", withColumnNames: ["ExpenseType", "ExpenseDescription", "ExpenseDate", "Comments", "ImagePath", "Location1", "Location2", "PricexLiter", "OdometerEnd", "Value", "Distance2Ignore","CurrencyUsed"], andValues: objects, withCondition: "_rowid_ = \(_expense2Modif!.ID)")

                if(!bSuccess){
                    //There was a problem saving the changes for this Expense
                    Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorsavingexpensedetail")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                }
            }
        }
        else
        {
            // estem afegint una Despesa nova a la llista
            if let trip = _currentTrip {
                var expense = Expense()
                
                expense.TripID = trip.ID
                expense.ExpenseDescription = textExpenseDescription.text!
                expense.ExpenseType = expenseType()
                expense.ExpenseDate = _selectedDate
                expense.Comments = textComments.text!
                expense.Location1 = textLocation1.text!
                expense.Location2 = textLocation2.text!
                expense.PricexLiter =  Double(textPricexLiterValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textPricexLiterValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                expense.OdometerEnd = Double(textOdometerValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometerValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                expense.ExpenseValue = Double(textExpenseValue.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textExpenseValue.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                expense.Distance2Ignore = Double(textDistance2Ignore.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textDistance2Ignore.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                expense.OdometerStart = trip.OdometerStart + trip.TotalDistance
                expense.CurrencyUsed = buttonCurrencySymbol.title(for: .normal)!

                if(_bPictureChanged) {
                    expense.ExpenseImagePath = "Expenses/\(expense.ExpenseDescription)\(Date().day())\(Date().hour())\(Date().minute())\(Date().second()).jpg"
                } else {
                    expense.ExpenseImagePath = "Expenses/DefaultExpense.jpg"
                }

                Tools.saveImageToLocalPath(expense.ExpenseImagePath, withImage: imageExpensePicture.image!, andCompressionFactor: 0.5, andResizeWithWidth: 400)

                //Afegim la expense a la BBDD
                var objects = [Any]()
                var strError = ""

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
                    //There was a problem saving the changes for this Expense: \(strError). Please try again
                    Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorsavingexpensedetail")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                }
                return bSuccess
            } else {
                //"There was a problem saving the changes for this Expense, Current trip not found"
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_errorsavingexpensedetail2"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
        }
        
        return bSuccess
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
    
    @objc func exportButtonClicked(_ sender: AnyObject){
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneExportMethods") as! ExportMethodsTableViewController
        vc._bSingleExpense = true
        vc._currentTrip = self._currentTrip
        vc._expense2Export = self._expense2Modif
        vc._viewMode = 1
        
        let backItem = UIBarButtonItem()
        backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
        navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
        navigationController?.pushViewController(vc, animated: true)
    }
    // MARK: **************** LocationManager Delegate **********
    func LocationManagerFinishedLoadingData(reason: DELEGATE_REASON, withObject a_item: Any?) {
        switch reason {
        case .LOCATION1:
            if let value = a_item as? String {
                self.textLocation1.text = value
            }
        case .LOCATION2:
            if let value = a_item as? String {
                self.textLocation2.text = value
            }
        case .LOCATION_OBJECT:
//            if let value = a_item as? CLLocation {
//
//            }
            break
        default:
            //Current Location cannot be retrieved
            let banner = NotificationBanner(title: "Error", subtitle: Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_locationcantberetrieved") , style: .danger)
            banner.duration = 5
            banner.show()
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
        imageExpensePicture.image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
        _bPictureChanged=true
    }

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        if(segue.identifier == "segueSelectDate") {
            if let vc = segue.destination as? SelectDateViewController {
                
                vc._vcAddExpense = self
                if(_bModification) {
                    vc._dateCaller = .MODIFY_EXPENSE
                    vc._expense2Modify = self._expense2Modif
                } else {
                    vc._dateCaller = .NEW_EXPENSE
                }
            }
        } else if(segue.identifier == "segueSelectCurrency") {
            if let vc = segue.destination as? CurrencySymbolViewController {
                
                vc._vcAddExpense = self
                if(_bModification) {
                    vc._dateCaller = .MODIFY_EXPENSE
                    vc._expense2Modify = self._expense2Modif
                } else {
                    vc._dateCaller = .NEW_EXPENSE
                }
            }
        } //else if(segue.identifier == "segueShowExportMethod") {
//            if let vc = segue.destination as? ExportMethodsTableViewController {
//
//                vc._bSingleExpense=true
//                vc._currentTrip=self._currentTrip
//                vc._expense2Export = self._expense2Modif
//            }
//        }
    }
    

}
