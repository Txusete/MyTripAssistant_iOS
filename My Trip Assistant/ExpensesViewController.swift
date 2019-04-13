//
//  ExpensesViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 11.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import Firebase
import NotificationBannerSwift

class ExpensesViewController: UIViewController,UITableViewDelegate,UITableViewDataSource {
    
    var _dTotalPetrol = 0.0
    var _dTotalTolls = 0.0
    var _dTotalFood = 0.0
    var _dTotalTransport = 0.0
    var _dTotalAccomodation = 0.0
    var _dTotalOthers = 0.0
    var _petrolExpenses = [Expense]()
    var _tollExpenses = [Expense]()
    var _transportExpenses = [Expense]()
    var _foodExpenses = [Expense]()
    var _accomodationExpenses = [Expense]()
    var _otherExpenses = [Expense]()
    var _currentTrip: Trip?
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var tableExpenses: UITableView!
    @IBOutlet var buttonAdd: UIButton!
    @IBOutlet var buttonDelete: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        tableExpenses.delegate = self
        tableExpenses.dataSource = self
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        if let trip = _currentTrip {
            loadExpensesForTrip(trip)
        }
        tableExpenses.reloadData()
    }
    
    @IBAction func buttonAddExpense_Clicked(_ sender: Any) {
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneNewExpense") as! AddExpenseViewController
        vc._currentTrip = self._currentTrip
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
        tableExpenses.setEditing(!tableExpenses.isEditing, animated: true) // Set opposite value of current editing status
        if(tableExpenses.isEditing)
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
    
    func loadExpensesForTrip(_ trip:Trip) {
        var bSuccess = false
        var strError = ""
        var dictExpenses = Dictionary<Int,[Any?]>()
        _foodExpenses.removeAll()
        _tollExpenses.removeAll()
        _otherExpenses.removeAll()
        _petrolExpenses.removeAll()
        _transportExpenses.removeAll()
        _accomodationExpenses.removeAll()
        _dTotalPetrol = 0.0
        _dTotalTolls = 0.0
        _dTotalFood = 0.0
        _dTotalTransport = 0.0
        _dTotalAccomodation = 0.0
        _dTotalOthers = 0.0
        
        (dictExpenses, bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID) ORDER BY ExpenseDate ASC", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
        
        if(!bSuccess) {
            let banner = NotificationBanner(title: "Error occurred while retrieving Expenses", subtitle: strError , style: .warning)
            banner.show()
        } else {
            for rawExpense in dictExpenses.values {
                if let expense = Tools.decodeExpenseFromArray(rawExpense) {
                    switch expense.ExpenseType{
                    case .ACCOMODATION:
                        _dTotalAccomodation = _dTotalAccomodation + expense.ExpenseValue
                        _accomodationExpenses.append(expense)
                    case .FOOD:
                        _dTotalFood = _dTotalFood + expense.ExpenseValue
                        _foodExpenses.append(expense)
                    case .OTHERS:
                        _dTotalOthers = _dTotalOthers + expense.ExpenseValue
                        _otherExpenses.append(expense)
                    case .PETROL:
                        _dTotalPetrol = _dTotalPetrol + expense.ExpenseValue
                        _petrolExpenses.append(expense)
                    case .TOLLS:
                        _dTotalTolls = _dTotalTolls + expense.ExpenseValue
                        _tollExpenses.append(expense)
                    case .TRANSPORT:
                        _dTotalTransport = _dTotalTransport + expense.ExpenseValue
                        _transportExpenses.append(expense)
                    }
                }
            }
        }
    }
    
//    func numberOfRowsForSection(_ section: Int) -> Int {
//        var expenses = [Expense]()
//        var currentSection = -1
//
//        if(_petrolExpenses.count > 0) {
//            currentSection = currentSection + 1
//            if(currentSection == section) {
//                return _petrolExpenses.count
//            }
//        }
//
//    }
    
    // MARK: ************* Table View Delegates ****************
    func numberOfSections(in tableView: UITableView) -> Int {
//        var sections = 0
//
//        if(_petrolExpenses.count > 0) {
//            sections = sections + 1
//        }
//        if(_tollExpenses.count > 0) {
//            sections = sections + 1
//        }
//        if(_accomodationExpenses.count > 0) {
//            sections = sections + 1
//        }
//        if(_transportExpenses.count > 0) {
//            sections = sections + 1
//        }
//        if(_foodExpenses.count > 0) {
//            sections = sections + 1
//        }
//        if(_otherExpenses.count > 0) {
//            sections = sections + 1
//        }
//
//        return sections
        return 6
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        switch section {
        case 0:
            return _petrolExpenses.count
        case 1:
            return _tollExpenses.count
        case 2:
            return _accomodationExpenses.count
        case 3:
            return _transportExpenses.count
        case 4:
            return _foodExpenses.count
        case 5:
            return _otherExpenses.count
        default:
            return 0
        }
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String?
    {
        switch section
        {
        case 0:
            //Petrol
            return "Petrol (\((_dTotalPetrol*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        case 1:
            //Tolls
            return "Tolls/Parkings (\((_dTotalTolls*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        case 2:
            //accomodation
            return "Accomodation (\((_dTotalAccomodation*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        case 3:
            //Transport
            return "Transport (\((_dTotalTransport*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        case 4:
            //Food
            return "Food (\((_dTotalFood*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        case 5:
            //Others
            return "Others (\((_dTotalOthers*100).rounded()/100) \(Config.sharedInstance.currencyUnit))"
        default:
            return ""
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell =  tableView.dequeueReusableCell(withIdentifier: "cellExpense", for: indexPath) as! ExpenseTableViewCell
        
        var currentExpense: Expense?
        
        switch indexPath.section
        {
        case 0:
            //Petrol
            currentExpense = _petrolExpenses[indexPath.row]
        case 1:
            //Tolls
            currentExpense = _tollExpenses[indexPath.row]
        case 2:
            //accomodation
            currentExpense = _accomodationExpenses[indexPath.row]
        case 3:
            //Transport
            currentExpense = _transportExpenses[indexPath.row]
        case 4:
            //Food
            currentExpense = _foodExpenses[indexPath.row]
        case 5:
            //Others
            currentExpense = _otherExpenses[indexPath.row]
        default:
            break
        }
        
        if let expense = currentExpense {
            cell.labelExpenseDesc.text = expense.ExpenseDescription
            cell.labelDate.text = "Date: \(expense.ExpenseDate.today2StringNoTime())"
            cell.labelSpent.text = "Spent: \(expense.ExpenseValue)  \(Config.sharedInstance.currencyUnit)"
            cell.labelLocation1.text = expense.Location1
            
            //Picture
            if(Tools.checkIfFileExistsAtDocumentsPath(expense.ExpenseImagePath))
            {
                cell.imageExpensePicture.image = Tools.getLocalImageWithPath(expense.ExpenseImagePath)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
//        if editingStyle == .delete
//        {
//            //Eliminar Gasto - Està segur@ de querer eliminar este Gasto?
//            let ac = UIAlertController(title: "Delete Expense", message:"Are you sure you want to eliminate this Expense? This action cannot be undone", preferredStyle: .actionSheet)
//            
//            //Borrar
//            let eliminar = UIAlertAction(title: "Delete", style: .destructive, handler:
//            { (alert) in
//                
//                //volem esborrar una Despesa
//                if let trip = Tools.decodeTripFromArray(self._dictTrips[indexPath.row]!) {
//                    var bSuccess = false
//                    var strError = ""
//                    
//                    //Primer esborrem la entrada a la taula Trips i la seva imatge
//                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Trips", withCondition: "_rowid_ = \(trip.ID)")
//                    
//                    if(!bSuccess) {
//                        let banner = NotificationBanner(title: "Error deleting Trip", subtitle: strError , style: .warning)
//                        banner.show()
//                        return
//                    } else {
//                        self.loadTrips()
//                        self.tableExpenses.reloadData()
//                    }
//                    
//                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(trip.TripImagePath)
//                    
//                    if(!bSuccess) {
//                        let banner = NotificationBanner(title: "Error deleting Image Trip", subtitle: strError , style: .warning)
//                        banner.show()
//                    }
//                    
//                    //Finalment esborrem totes les possibles expenses i les seves imatges
//                    var dictResults = Dictionary<Int,[Any?]>()
//                    (dictResults,bSuccess,strError) = SQLiteWrapper.sharedInstance.searchWithQuery("SELECT _rowid_, TripID, ExpenseType, ExpenseDescription, ExpenseDate, Comments, ImagePath, Location1, Location2, PricexLiter, OdometerStart, OdometerEnd, Value, Distance2Ignore FROM Expenses WHERE TripID = \(trip.ID)", forTypes: ["Int64","Int","String","String","Date","String","String","String","String","Double","Double","Double","Double","Double"])
//                    
//                    if(!bSuccess) {
//                        let banner = NotificationBanner(title: "Error occurred while retrieving Expenses associated to this trip", subtitle: strError , style: .warning)
//                        banner.show()
//                        return
//                    } else {
//                        for rawExpense in dictResults.values {
//                            if let expense = Tools.decodeExpenseFromArray(rawExpense) {
//                                if(expense.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
//                                    (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(expense.ExpenseImagePath)
//                                    
//                                    if(!bSuccess) {
//                                        let banner = NotificationBanner(title: "Error deleting  Expense image", subtitle: strError , style: .warning)
//                                        banner.show()
//                                    }
//                                }
//                            }
//                        }
//                        
//                        //finally we delete the expenses from the table itself
//                        (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Expenses", withCondition: "TripID = \(trip.ID)")
//                        
//                        if(!bSuccess) {
//                            let banner = NotificationBanner(title: "Error deleting Trip", subtitle: strError , style: .warning)
//                            banner.show()
//                        }
//                    }
//                } else {
//                    let banner = NotificationBanner(title: "Error deleting Trip", subtitle: "Found nil" , style: .warning)
//                    banner.show()
//                }
//                
//                self.toggleEditing()
//            })
//            
//            //Cancelar
//            let cancel = UIAlertAction(title: "Cancel", style: .cancel) { (alert) in
//                self.toggleEditing()
//                
//            }
//            
//            ac.addAction(eliminar)
//            ac.addAction(cancel)
//            
//            ac.popoverPresentationController?.sourceView=self.view
//            ac.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.midX,y: self.view.bounds.maxY, width: 0, height: 0)
//            ac.popoverPresentationController?.permittedArrowDirections=[]
//            
//            self.present(ac, animated: true, completion: nil)
//        }
    }
    
    
    // MARK: - Navigation
    
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        
        if(segue.identifier=="segueShowExpense") {
            if let vc = segue.destination as? AddExpenseViewController {

                if let indexPath = tableExpenses.indexPathForSelectedRow  {
                    vc._currentTrip = self._currentTrip
                    vc._bModification = true
                    switch indexPath.section
                    {
                    case 0:
                        //Petrol
                        vc._expense2Modif = _petrolExpenses[indexPath.row]
                    case 1:
                        //Tolls
                        vc._expense2Modif = _tollExpenses[indexPath.row]
                    case 2:
                        //accomodation
                        vc._expense2Modif = _accomodationExpenses[indexPath.row]
                    case 3:
                        //Transport
                        vc._expense2Modif = _transportExpenses[indexPath.row]
                    case 4:
                        //Food
                        vc._expense2Modif = _foodExpenses[indexPath.row]
                    case 5:
                        //Others
                        vc._expense2Modif = _otherExpenses[indexPath.row]
                    default:
                        break
                    }
                    
                }
            }
        }
    }
    
    
}

