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

class TripsViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    var _dictTrips = Dictionary<Int,[Any?]>()
    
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
        
        loadTrips()
        tableTrips.reloadData()
    }
    
    @IBAction func buttonAddTrip_Clicked(_ sender: Any) {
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
        tableTrips.setEditing(!tableTrips.isEditing, animated: true) // Set opposite value of current editing status
        if(tableTrips.isEditing)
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
    
    func loadTrips() {
        var bSuccess = false
        var strError = ""
        _dictTrips.removeAll()
        
        (_dictTrips, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart FROM Trips", forTypes: ["Int64","String","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error retrieving Trips", subtitle: strError , style: .danger)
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
            cell.labelDate.text = "Date: \(trip.TripStartDate.today2StringNoTime())"
            cell.labelTotalSpent.text = "Total Spent: \(trip.TotalMoney)  \(Config.sharedInstance.currencyUnit)"
            
            //Picture
            if(Tools.checkIfFileExistsAtDocumentsPath(trip.TripImagePath))
            {
                cell.imageTripPicture.image = Tools.getLocalImageWithPath(trip.TripImagePath)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete
        {
            //Eliminar Viaje - Està segur@ de querer eliminar este Viaje?
            let ac = UIAlertController(title: "Delete Trip", message:"Are you sure you want to eliminate this Trip? This action cannot be undone", preferredStyle: .actionSheet)
            
            //Borrar
            let eliminar = UIAlertAction(title: "Delete", style: .destructive, handler:
            { (alert) in
                
                //volem esborrar un Viatge
                if let trip = Tools.decodeTripFromArray(self._dictTrips[indexPath.row]!) {
                    var bSuccess = false
                    var strError = ""
                    
                    //Primer esborrem la entrada a la taula Trips i la seva imatge
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Trips", withCondition: "_rowid_ = \(trip.ID)")
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error deleting Trip", subtitle: strError , style: .warning)
                        banner.show()
                        return
                    } else {
                        self.loadTrips()
                        self.tableTrips.reloadData()
                    }
                    
                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(trip.TripImagePath)
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error deleting Image Trip", subtitle: strError , style: .warning)
                        banner.show()
                    }
                    
                    //Finalment esborrem totes les possibles expenses i les seves imatges
                    var dictResults = Dictionary<Int,[Any?]>()
                    (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID)", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
                    
                    if(!bSuccess) {
                        let banner = NotificationBanner(title: "Error occurred while retrieving Expenses associated to this trip", subtitle: strError , style: .warning)
                        banner.show()
                        return
                    } else {
                        for rawExpense in dictResults.values {
                            if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                                if(expense.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
                                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(expense.ExpenseImagePath)
                                    
                                    if(!bSuccess) {
                                        let banner = NotificationBanner(title: "Error deleting  Expense image", subtitle: strError , style: .warning)
                                        banner.show()
                                    }
                                }
                            }
                        }
                        
                        //finally we delete the expenses from the table itself
                        (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Expenses", withCondition: "TripID = \(trip.ID)")
                        
                        if(!bSuccess) {
                            let banner = NotificationBanner(title: "Error deleting Trip", subtitle: strError , style: .warning)
                            banner.show()
                        }
                    }
                } else {
                    let banner = NotificationBanner(title: "Error deleting Trip", subtitle: "Found nil" , style: .warning)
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
        
        if(segue.identifier=="segueModifyTrip") {
            if let vc = segue.destination as? AddTripViewController {
                vc._bModification=true
                if let index = tableTrips.indexPathForSelectedRow?.row  {
                    vc._trip2Modify =  Tools.decodeTripFromArray(self._dictTrips[index]!)
                }
            }
        }
    }
    
    
}
