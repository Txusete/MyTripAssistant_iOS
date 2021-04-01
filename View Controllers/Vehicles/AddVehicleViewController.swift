//
//  AddVehicleViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 29.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift

class AddVehicleViewController: UIViewController,UIImagePickerControllerDelegate,UINavigationControllerDelegate,UITextFieldDelegate {

    var _vehicle2Modify: Vehicle?
    var _bPictureChanged = false
    var _bAllowComeBack=false
    var _bModification = false
    var _bChangesSaved = false
    var _imagePicker: UIImagePickerController!
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var imageVehiclePicture: UIImageView!
    @IBOutlet var labelVehicleName: UILabel!
    @IBOutlet var textVehicleName: UITextField!
    @IBOutlet var labelOdometer: UILabel!
    @IBOutlet var textOdometer: UITextField!
    @IBOutlet var labelAvgeConsumptionx100: UILabel!
    @IBOutlet var labelAvgeConsumptionx100Value: UILabel!
    @IBOutlet var labelAvgeConsumptionSingle: UILabel!
    @IBOutlet var labelAvgeConsumptionSingleValue: UILabel!
    @IBOutlet var labelAvgeDistance: UILabel!
    @IBOutlet var labelAvgeDistanceValue: UILabel!
    @IBOutlet var labelAvgeDistanceRefueling: UILabel!
    @IBOutlet var labelAvgeDistanceRefuelingValue: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        textOdometer.delegate = self
        textVehicleName.delegate = self
        
       // let saveButton: UIBarButtonItem = UIBarButtonItem.init(title: Translations.sharedInstance.getPrompt4Key("General_Save"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
        let saveButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Save.png"),style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.saveButtonClicked(_:)))
        self.navigationItem.rightBarButtonItem = saveButton
        
        _imagePicker =  UIImagePickerController()
        _imagePicker.delegate = self
        _imagePicker.sourceType = .photoLibrary
        
        if(_bModification)
        {
            //volem modificar un vehicle, passem a mostrar-lo
            if let vehicle = self._vehicle2Modify {
                //we are modifying / viewing an existing Vehicle
                self.textVehicleName.text=vehicle.VehicleName
                self.textOdometer.text = "\((vehicle.Odometer*1000).rounded()/1000)" //String.localizedStringWithFormat("%.3f", vehicle.Odometer)
                
                if(Tools.checkIfFileExistsAtDocumentsPath(vehicle.VehicleImagePath))  {
                    imageVehiclePicture.image = Tools.getLocalImageWithPath(vehicle.VehicleImagePath)
                }
                
                self.labelAvgeConsumptionx100Value.text = "\((vehicle.AvgeConsumptionx100*100).rounded()/100)" //String.localizedStringWithFormat("%.2f", vehicle.AvgeConsumptionx100)
                self.labelAvgeConsumptionSingleValue.text = "\((vehicle.AvgeConsumption*100).rounded()/100)" // String.localizedStringWithFormat("%.2f", vehicle.AvgeConsumption)
                self.labelAvgeDistanceValue.text = "\((vehicle.AvgeDistancePerLitre*100).rounded()/100)"  //String.localizedStringWithFormat("%.2f", vehicle.AvgeDistancePerLitre)
                self.labelAvgeDistanceRefuelingValue.text = "\((vehicle.AvgeDistanceRefueling*100).rounded()/100)"  //String.localizedStringWithFormat("%.2f", vehicle.AvgeDistanceRefueling)
            }
        }
        else
        {
           // textVehicleName.becomeFirstResponder()
            
            self.labelAvgeConsumptionx100Value.text = "NA"
            self.labelAvgeConsumptionSingleValue.text = "NA"
            self.labelAvgeDistanceValue.text = "NA"
            self.labelAvgeDistanceRefuelingValue.text = "NA"
        }        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        loadPrompts()
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
    }
    
    override func shouldPopOnBackButton() -> Bool
    {
        if(self.formIsModified())
        {
            if(!_bChangesSaved)
            {
                //Vehículo no guardado! - Los cambios efectuados a este vehículo no han sido guardados, està segur@ de querer descartar los cambios?
                let ac = UIAlertController(title:Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_vehiclenotsaved"), message: Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_vehiclenotsaveddetail"), preferredStyle: .actionSheet)
                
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
    
    @IBAction func imageTapped(_ sender: UITapGestureRecognizer)
    {
        //Seleccionar Imagen - Elegir fuente de la imagen. \nSe recomienda utilizar imagenes en formato apaisado
        let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Select image"), message: Translations.sharedInstance.getPrompt4Key("General_Select image source"), preferredStyle: .actionSheet)
        
        //Ampliar Imagen
        let zoom = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Zoom in"), style: .destructive, handler: { (alert) in
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "sceneImageZoom") as! ImageZoomViewController
            
            popOverVC._image2Use = self.imageVehiclePicture.image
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
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        if(self._bModification){
            self.title = Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_titleModif")
        } else {
            self.title = Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_title")
        }
        labelVehicleName.text = Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_vehiName")
        labelOdometer.text = Translations.sharedInstance.getPrompt4Key("AddExpenseViewController_odometer")
        
        labelAvgeConsumptionx100.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption"))  (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false))):"
        labelAvgeConsumptionSingle.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge consumption"))  (\(Config.sharedInstance.getConsumptionUnits(forSingleUnit: true))):"
        labelAvgeDistance.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance"))  (\(Config.sharedInstance.getDistanceUnit())/\(Config.sharedInstance.getVolumeUnit())):"
        labelAvgeDistanceRefueling.text = "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_avge distance x refueling"))  (\(Config.sharedInstance.getDistanceUnit())):"
        
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/2854312485"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }

    func formIsModified() -> Bool
    {
        if(!_bModification)
        {
            if(textVehicleName.text != "" || textOdometer.text != "" || _bPictureChanged)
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
            //estàvem modificant / mirant un vehicle en detall
            if let vehicle = _vehicle2Modify
            {
                if(vehicle.VehicleName == textVehicleName.text && "\((vehicle.Odometer*1000).rounded()/1000)" == textOdometer.text && !_bPictureChanged)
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
            if _vehicle2Modify != nil
            {
                //volem desar els canvis a un vehicle ja existent
                //Modificar Paso - Está segur@ de querer modificar los datos de este vehiculo? Los cambios no se podrán deshacer
                let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("General_Question"), message:  Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_modifyvehicledetail"), preferredStyle: .actionSheet)
                
                //Guardar cambios
                let descartar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Save changes"), style: .default, handler: { (alert) in
                    
                    if(self.saveVehicle())
                    {
                        self._bChangesSaved = true
                        self._bAllowComeBack = true
                        self.navigationController?.popViewController(animated: true)
                    }
                    else
                    {
                        //No se han podido guardar los datos de este vehículo en la base de datos, inténtelo más tarde!
                        let ac2 = UIAlertController(title: "ERROR!", message: Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_errorsavingvehicle"), preferredStyle: .actionSheet)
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
            //volem afegir un vehicle nou a la BD
            view.endEditing(true)
            if((textVehicleName.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="" || textOdometer.text?.trimmingCharacters(in: .whitespacesAndNewlines)=="") && !_bPictureChanged)
            {
                //No puede añadirse un Vehículo vacío
                Tools.alertPopUpWithMessage(Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_missingFields"), withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
            }
            else
            {
                if(self.saveVehicle())
                {
                    self._bChangesSaved = true
                    self._bAllowComeBack = true
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    func saveVehicle() -> Bool
    {
        var bSuccess=false
        
        if(_bModification)
        {
            if _vehicle2Modify != nil
            {
                _vehicle2Modify?.Odometer = Double(textOdometer.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometer.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
                _vehicle2Modify?.VehicleName = textVehicleName.text!
                
                if(_bPictureChanged)
                {
                    _vehicle2Modify?.VehicleImagePath = "Vehicles/\(_vehicle2Modify?.VehicleName ?? "vehicle").jpg"
                    Tools.saveImageToLocalPath((_vehicle2Modify?.VehicleImagePath)!, withImage: imageVehiclePicture.image!, andCompressionFactor: 0, andResizeWithWidth: -1)
                }
                
                //UPDATEJEM BD
                var objects = [Any]()
                var strError = ""
                objects.append(_vehicle2Modify!.VehicleName)
                objects.append(_vehicle2Modify!.Odometer)
                objects.append(_vehicle2Modify!.VehicleImagePath)
                
                (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Vehicles", withColumnNames: ["VehicleName","Odometer","ImagePath"], andValues: objects, withCondition: "_rowid_ = \(_vehicle2Modify!.ID)")
                
                if(!bSuccess){
                    //There was a problem saving the changes for this Vehicle: \(strError). Please try again"
                     Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_missingFields")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                }
            }
        }
        else
        {
            // estem afegint un vehicle nou a la llista
            var vehicle = Vehicle()
            
            vehicle.VehicleName = textVehicleName.text!
            vehicle.Odometer = Double(textOdometer.text!.replacingOccurrences(of: ",", with: ".").numbers != "" ? textOdometer.text!.replacingOccurrences(of: ",", with: ".").numbers : "0")!
            
            if(_bPictureChanged) {
                vehicle.VehicleImagePath = "Vehicles/\(vehicle.VehicleName).jpg"
            } else {
                vehicle.VehicleImagePath = "Vehicles/DefaultVehicle.jpg"
            }
            
            Tools.saveImageToLocalPath(vehicle.VehicleImagePath, withImage: imageVehiclePicture.image!, andCompressionFactor: 0, andResizeWithWidth: -1)
            
            //Afegim el vehicle a la BBDD
            var objects = [Any]()
            var strError = ""
            
            objects.append(vehicle.VehicleName)
            objects.append(vehicle.Odometer)
            objects.append(vehicle.AvgeConsumption)
            objects.append(vehicle.AvgeConsumptionx100)
            objects.append(vehicle.VehicleImagePath)
            objects.append(vehicle.AvgeDistanceRefueling)
            objects.append(vehicle.AvgeDistancePerLitre)
            objects.append(false)

            (bSuccess,strError) = SQLiteWrapper.sharedInstance.insertRowInTable("VEHICLES", withColumnNames: "VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre,DefaultVehicle", andValues: objects)
            
            if(!bSuccess) {
                //There was a problem saving the changes for this Vehicle: \(strError). Please try again"
                Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("AddVehicleViewController_missingFields")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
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
    func textFieldDidBeginEditing(_ textField: UITextField)
    {
        textField.selectAll(nil)//si no ponemos nil, se selecciona todo el texto y muestra el menú de copy/paste...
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
        imageVehiclePicture.image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage
        
        _bPictureChanged=true
    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
