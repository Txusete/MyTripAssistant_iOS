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

class VehiclesViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
   
    var _dictVehicles = Dictionary<Int,[Any?]>()
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var tableVehicles: UITableView!
    @IBOutlet var buttonAdd: UIButton!
    @IBOutlet var buttonDelete: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        tableVehicles.delegate = self
        tableVehicles.dataSource = self
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        loadVehicles()        
        tableVehicles.reloadData()
    }
    
    @IBAction func buttonAddVehicle_Clicked(_ sender: Any) {
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneAddVehicle") as! AddVehicleViewController
        //vc._recipeType = self._recipeType
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func buttonDelete_Clicked(_ sender: Any) {
         toggleEditing()
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        request.testDevices = [Config.GoogleAddsTestDevice,kGADSimulatorID]
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/3646851108"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    @objc private func toggleEditing()
    {
        tableVehicles.setEditing(!tableVehicles.isEditing, animated: true) // Set opposite value of current editing status
        if(tableVehicles.isEditing)
        {
            //Hecho
            buttonDelete.setTitle("Done", for: UIControl.State.normal)
        }
        else
        {
            //Borrar
            buttonDelete.setTitle("Delete", for: UIControl.State.normal)
        }
    }
    
    func loadVehicles() {
        var bSuccess = false
        var strError = ""
        _dictVehicles.removeAll()
        
        (_dictVehicles, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_,VehicleName,Odometer,AvgeConsumptionSingle,AvgeConsumptionX100,ImagePath,AvgeKMxDeposit,AvgeDistancePerLitre, DefaultVehicle FROM VEHICLES WHERE DefaultVehicle=0", forTypes: ["Int64","String","Double","Double","Double","String","Double","Double","Bool"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error retrieving Vehicles", subtitle: strError , style: .danger)
            banner.show()
        }
    }
    
    // MARK: ************* Table View Delegates ****************
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return _dictVehicles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell =  tableView.dequeueReusableCell(withIdentifier: "cellVehicle", for: indexPath) as! VehicleTableViewCell
        
         if let vehicle = Tools.decodeVehicleFromArray(_dictVehicles[indexPath.row]!) {
            cell.labelVehicleName.text = vehicle.VehicleName
            cell.labelOdometer.text = "Odometer: \((vehicle.Odometer*1000).rounded()/1000)   \(Config.sharedInstance.getDistanceUnit())"
            cell.labelConsumption.text = "Avge: \((vehicle.AvgeConsumptionx100*100).rounded()/100)  \(Config.sharedInstance.getConsumptionUnits(forSingleUnit: false))"
            
            //Picture
            if(Tools.checkIfFileExistsAtDocumentsPath(vehicle.VehicleImagePath))
            {
                cell.imageVehiclePicture.image = Tools.getLocalImageWithPath(vehicle.VehicleImagePath)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete
        {
            //Eliminar Vehicle - Està segur@ de querer eliminar este Vehículo?
            let ac = UIAlertController(title: "Delete Vehicle", message:"Are you sure you want to eliminate this Vehicle? This action cannot be undone", preferredStyle: .actionSheet)
            
            //Borrar
            let eliminar = UIAlertAction(title: "Delete", style: .destructive, handler:
            { (alert) in
                
                //volem esborrar un Vehicle
                if let vehicle = Tools.decodeVehicleFromArray(self._dictVehicles[indexPath.row]!) {
                    var bSuccess = false
                    var strError = ""
                    
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Vehicles", withCondition: "_rowid_ = \(vehicle.ID)")

                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error deleting vehicle", subtitle: strError , style: .warning)
                        banner.show()
                        
                    } else {
                        self.loadVehicles()
                        self.tableVehicles.reloadData()
                    }
                 } else {
                    let banner = NotificationBanner(title: "Error deleting vehicle", subtitle: "Found nil" , style: .warning)
                    banner.show()
                }
                
                self.toggleEditing()
            })
            
            //Cancelar
            let cancel = UIAlertAction(title: "Cancel", style: .cancel) { (alert) in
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
    
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        if(segue.identifier=="segueModifyVehicle") {
            if let vc = segue.destination as? AddVehicleViewController {
                vc._bModification=true
                if let index = tableVehicles.indexPathForSelectedRow?.row  {
                    vc._vehicle2Modify =  Tools.decodeVehicleFromArray(self._dictVehicles[index]!)
                }
            }
        }
    }
    

}
