//
//  MainMenuTableViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 23.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import NotificationBannerSwift

class MainMenuTableViewController: UITableViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        super.viewWillAppear(animated)
        
        self.checkDefaultTrip()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(false, animated: animated)
        super.viewWillDisappear(animated)            
    }
    
    // MARK: ***** CALCULATIONS *****
    
    /// Busquem a la BBDD si hi ha algun trip configurat com a trip actual
    func checkDefaultTrip() {
        var value = Dictionary<Int,[Any?]>()
        
        (value,_,_) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripName, OdometerStart, TotalDistance, TripDescription, AvgeConsumptionSingle ,AvgeConsumptionX100 ,ImagePath , AvgeKMxDeposit ,AvgeDistancePerLitre , DefaultTrip , VehicleID , TotalMoney , DateStart FROM Trips WHERE DefaultTrip=1", forTypes: ["Int64","String","Double","Double","String","Double","Double","String","Double","Double","Bool","Int64","Double","Date"])
        
        if(value.count > 0){
            if let trip = Tools.decodeTripFromArray(value[0]!) {
                if let current = Config.sharedInstance.currentTrip {
                    if(trip.ID != current.ID){
                        let banner = NotificationBanner(title: "Current Trip", subtitle: trip.TripName , style: .info)
                        banner.duration = 3
                        banner.show()
                    }
                } else {
                    let banner = NotificationBanner(title: "Current Trip", subtitle: trip.TripName , style: .info)
                    banner.duration = 3
                    banner.show()
                }
                Config.sharedInstance.currentTrip = trip
            } else {
                Config.sharedInstance.currentTrip = nil
            }
        }
    }
    
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return 4
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return self.view.frame.height/3.3
    }
    
    /*
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cellMainMenu", for: indexPath)

        // Configure the cell...
        
       // cell.frame.height = self.view.frame.height/3

        return cell
    }*/
    

    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCellEditingStyle, forRowAt indexPath: IndexPath) {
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

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        if segue.identifier == "segueShowTripSummary" {
            if let trip = Config.sharedInstance.currentTrip{
                if let vc = segue.destination as? CurrentTripViewController {
                    vc._currentTrip = trip
                }
            } else {
                let banner = NotificationBanner(title: "Error!", subtitle: "A Default Trip cant be found. Please set one of the trips as Default (or create), before using this function" , style: .warning)
                banner.duration = 5
                banner.show()
            }
        }
    }
    
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        if identifier == "segueShowTripSummary" {
            if(Config.sharedInstance.currentTrip == nil) {
                let banner = NotificationBanner(title: "Error!", subtitle: "A Default Trip cant be found. Please set one of the trips as Default (or create), before using this function" , style: .warning)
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
