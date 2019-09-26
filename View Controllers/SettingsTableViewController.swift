//
//  SettingsTableViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 06.05.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit

class SettingsTableViewController: UITableViewController {

    @IBOutlet var labelDistance: UILabel!
    @IBOutlet var labelVolume: UILabel!
    @IBOutlet var labelLanguage: UILabel!
    @IBOutlet var labelCurrency: UILabel!
    @IBOutlet var segmentDistance: UISegmentedControl!
    @IBOutlet var segmentVolume: UISegmentedControl!
    @IBOutlet var segmentDate: UISegmentedControl!
    @IBOutlet var labelDate: UILabel!
    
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
        
        if(Config.sharedInstance.distanceUnits == .METRIC) {
            segmentDistance.selectedSegmentIndex = 0
        } else {
            segmentDistance.selectedSegmentIndex = 1
        }
        
        if(Config.sharedInstance.volumeUnits == .METRIC) {
            segmentVolume.selectedSegmentIndex = 0
        } else {
            segmentVolume.selectedSegmentIndex = 1
        }
        
        if(Config.sharedInstance.dateFormat == .METRIC) {
            segmentDate.selectedSegmentIndex = 0
        } else {
            segmentDate.selectedSegmentIndex = 1
        }
        
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_title")
        labelDistance.text = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_distance")
        labelVolume.text = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_volume")
        labelCurrency.text = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_currency")
        labelLanguage.text = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language")
        labelDate.text = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_date")
         //segmentDistance.setTitle(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language"), forSegmentAt: 0)
        segmentDistance.setTitle(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_mile"), forSegmentAt: 1)
        segmentVolume.setTitle(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_liter"), forSegmentAt: 0)
        segmentVolume.setTitle(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_galon"), forSegmentAt: 1)
    }
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        if(section == 0) {
            return 3
        } else {
            return 2
        }
    }

    @IBAction func segmentDistance_selectedChanged(_ sender: Any) {
        if(segmentDistance.selectedSegmentIndex == 0) {
            Config.sharedInstance.distanceUnits = .METRIC
        } else {
            Config.sharedInstance.distanceUnits = .IMPERIAL
        }
        
        Config.sharedInstance.saveConfig()
    }
    
    @IBAction func segmentVolume_selectedChanged(_ sender: Any) {
        if(segmentVolume.selectedSegmentIndex == 0) {
            Config.sharedInstance.volumeUnits = .METRIC
        } else {
            Config.sharedInstance.volumeUnits = .IMPERIAL
        }
        
        Config.sharedInstance.saveConfig()
    }
    
    @IBAction func segmentDate_selectedChanged(_ sender: Any) {
        if(segmentDate.selectedSegmentIndex == 0) {
            Config.sharedInstance.dateFormat = .METRIC
        } else {
            Config.sharedInstance.dateFormat = .IMPERIAL
        }
        
        Config.sharedInstance.saveConfig()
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

    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        let backItem = UIBarButtonItem()
        backItem.title = Translations.sharedInstance.getPrompt4Key("General_Back") //"Back"
        navigationItem.backBarButtonItem = backItem // This will show in the next view controller being pushed
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backItem // This will show in the next view controller being pushed
    }
    

}
