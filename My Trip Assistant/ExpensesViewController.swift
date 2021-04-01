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
import MessageUI

class ExpensesViewController: UIViewController,UITableViewDelegate,UITableViewDataSource,MFMailComposeViewControllerDelegate {
    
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
    var _expenseDates = [Date]()
    var _expensesByDate = Dictionary<Int,[Expense]>()
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var tableExpenses: UITableView!
    @IBOutlet var buttonAdd: UIButton!
    @IBOutlet var buttonDelete: UIButton!
    @IBOutlet var segmentSortType: UISegmentedControl!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
//        let exportButton: UIBarButtonItem = UIBarButtonItem.init(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_exportExpenses"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.exportButtonClicked(_:)))
        let exportButton: UIBarButtonItem = UIBarButtonItem.init(image: #imageLiteral(resourceName: "MenuIcon_Send.png"), style: UIBarButtonItem.Style.plain, target: self, action: #selector(self.exportButtonClicked(_:)))
        
        self.navigationItem.rightBarButtonItem = exportButton
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        tableExpenses.delegate = self
        tableExpenses.dataSource = self
        
        loadPrompts()
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        if let trip = _currentTrip {
            loadExpensesForTrip(trip)
            (_,_expenseDates,_) = Tools.getDatesForExpensesForTripWithID(trip.ID)
            
            for i in 0 ..< _expenseDates.count {
                var (_,records,_) = Tools.getExpensesForTripWithID(self._currentTrip!.ID, andDate: self._expenseDates[i].today2StringNoTime2())
                records.sort(by: Tools.sorterForExpenseByDateAsc)
                _expensesByDate[i] = records
            }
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
    
    @objc func exportButtonClicked(_ sender: AnyObject)
    {
        let storyBoard: UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyBoard.instantiateViewController(withIdentifier: "sceneExportMethods") as! ExportMethodsTableViewController
        //vc._vcExpenses = self
        vc._currentTrip = self._currentTrip
        navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func segmentSortType_ValueChanged(_ sender: Any) {
        tableExpenses.reloadData()
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("ExpensesViewController_title")
        
        self.buttonAdd.setTitle(Translations.sharedInstance.getPrompt4Key("General_Add"), for: UIControl.State.normal)
        self.buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Delete"), for: UIControl.State.normal)
        
        self.segmentSortType.setTitle(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_sortByType"), forSegmentAt: 0)
        self.segmentSortType.setTitle(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_sortByDate"), forSegmentAt: 1)
    }
    // MARK: *************** Calculations **************
  
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/6558144382"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    
    @objc private func toggleEditing()
    {
        tableExpenses.setEditing(!tableExpenses.isEditing, animated: true) // Set opposite value of current editing status
        if(tableExpenses.isEditing)
        {
            //Hecho
            buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Done"), for: UIControl.State.normal)
        }
        else
        {
            //Borrar
            buttonDelete.setTitle(Translations.sharedInstance.getPrompt4Key("General_Delete"), for: UIControl.State.normal)
        }
    }
    
    func loadExpensesForTrip(_ trip:Trip) {
        var bSuccess = false
        var strError = ""
        var expenses = [Expense]()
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
        var dTotalDistanceToIgnore = 0.0
        var dMaxOdometer = 0.0
        
        (bSuccess,expenses, strError) = Tools.getExpensesForTripWithID(trip.ID)
        
        if(!bSuccess) {
            //Error occurred while retrieving Expenses
            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error retrieving expenses"), subtitle: strError , style: .warning)
            banner.show()
        } else {
            for expense in expenses {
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
                    if(dMaxOdometer < expense.OdometerEnd) {
                        dMaxOdometer = expense.OdometerEnd
                    }
                    dTotalDistanceToIgnore = dTotalDistanceToIgnore + expense.Distance2Ignore
                case .TOLLS:
                    _dTotalTolls = _dTotalTolls + expense.ExpenseValue
                    _tollExpenses.append(expense)
                case .TRANSPORT:
                    _dTotalTransport = _dTotalTransport + expense.ExpenseValue
                    _transportExpenses.append(expense)
                }                
            }
            
            _petrolExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            _tollExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            _accomodationExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            _transportExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            _foodExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            _otherExpenses.sort(by: Tools.sorterForExpenseByDateAsc)
            
            if(_petrolExpenses.count > 0) {
                //potser acabem d'afegir una nova expense de petrol desde aquesta view, hem de recalcular la distància total del trip
                self._currentTrip?.TotalDistance = (dMaxOdometer - dTotalDistanceToIgnore - trip.OdometerStart) > 0 ? (dMaxOdometer - dTotalDistanceToIgnore - trip.OdometerStart) : 0
                
                if( self._currentTrip!.TotalDistance > 0) {
                    //updatejem BBDD
                    var bSuccess=false
                    var strError = ""
                    var objects = [Any]()
                    objects.append(self._currentTrip!.TotalDistance)
                    
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.updateRowInTable("Trips", withColumnNames: ["TotalDistance"], andValues: objects, withCondition: "_rowid_ = \(self._currentTrip!.ID)")
                    
                    if(!bSuccess){
                        //There was a problem saving the total distance for this Trip, please try again.
                        Tools.alertPopUpWithMessage("\(Translations.sharedInstance.getPrompt4Key("ExpensesViewController_errorSavingDistance")) \(strError)", withTitle: "ERROR!", viewController: self, andYPosition: self.view.bounds.midY)
                    }
                }
            }
        }
    }

    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?)
    {
        self.dismiss(animated: true, completion: nil)
    }
    
    func numberOfExpensesForDateInSection(_ section:Int) -> Int {
        let (_,expenses,_) = Tools.getExpensesForTripWithID(self._currentTrip!.ID, andDate: self._expenseDates[section].today2StringNoTime2())
        
        return expenses.count
    }
    
    func valueOfExpensesForDateInSection(_ section:Int) -> Double {
        let (_,expenses,_) = Tools.getExpensesForTripWithID(self._currentTrip!.ID, andDate: self._expenseDates[section].today2StringNoTime2())
        var dTotal = 0.0
        
        for expense in expenses {
            dTotal += expense.ExpenseValue
        }
        
        return dTotal
    }
    // MARK: ************* Table View Delegates ****************
    func numberOfSections(in tableView: UITableView) -> Int {

        if(segmentSortType.selectedSegmentIndex == 0) {
            //Per tipus de despesa
            return 6
        } else  {
            //Per data de la despesa
            return self._expenseDates.count
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if(segmentSortType.selectedSegmentIndex == 0) {
            //Per tipus de despesa
            switch section {
            case 0:
                if(_petrolExpenses.count == 0) {
                    return 1.0
                } else {
                    return 35
                }
            case 1:
                if(_tollExpenses.count == 0) {
                    return 1.0
                } else {
                    return 30
                }
            case 2:
                if(_accomodationExpenses.count == 0) {
                    return 1.0
                } else {
                    return 30
                }
            case 3:
                if(_transportExpenses.count == 0) {
                    return 1.0
                } else {
                    return 30
                }
            case 4:
                if(_foodExpenses.count == 0) {
                    return 1.0
                } else {
                    return 30
                }
            case 5:
                if(_otherExpenses.count == 0) {
                    return 1.0
                } else {
                    return 30
                }
            default:
                return 1.0
            }
        } else {
            //Per data de la despesa
            if(section == 0) {
                return 35
            } else {
                return 30
            }
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if(segmentSortType.selectedSegmentIndex == 0) {
            //Per tipus de despesa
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
        } else {
            //Per data de la despesa
            return numberOfExpensesForDateInSection(section)
        }
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String?
    {
        if(segmentSortType.selectedSegmentIndex == 0) {
            //Per tipus de despesa
            switch section
            {
            case 0:
                //Petrol
                return _petrolExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_petrol")) (\((_dTotalPetrol*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .PETROL)))"
            case 1:
                //Tolls
                return _tollExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_TollsParking")) (\((_dTotalTolls*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .TOLLS)))"
            case 2:
                //accomodation
                return _accomodationExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_accomodation")) (\((_dTotalAccomodation*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .ACCOMODATION)))"
            case 3:
                //Transport
                return _transportExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_transport")) (\((_dTotalTransport*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .TRANSPORT)))"
            case 4:
                //Food
                return _foodExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_food")) (\((_dTotalFood*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .FOOD)))"
            case 5:
                //Others
                return _otherExpenses.count == 0 ? "" : "\(Translations.sharedInstance.getPrompt4Key("CurrentTripViewController_others")) (\((_dTotalOthers*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andExpenseType: .OTHERS)))"
            default:
                return ""
            }
        } else {
            //Per data de la despesa
            if(Config.sharedInstance.dateFormat == .METRIC) {
                return _expenseDates[section].today2StringNoTime() + " (\((self.valueOfExpensesForDateInSection(section)*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andDate: _expenseDates[section].today2StringNoTime2())))"
            } else {
                return _expenseDates[section].today2StringNoTime2() + " (\((self.valueOfExpensesForDateInSection(section)*100).rounded()/100) \(Tools.getCurrencySymbolsUsedForTrip(tripID: _currentTrip!.ID, andDate: _expenseDates[section].today2StringNoTime2())))"
            }
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let myLabel = UILabel()
        myLabel.frame = CGRect(x: 10, y: 0, width: tableView.frame.width, height: 25)
        myLabel.font = UIFont.italicSystemFont(ofSize: 24)
        myLabel.text = self.tableView(tableView, titleForHeaderInSection: section)
        myLabel.textColor = UIColor.darkGray
        
        let headerView = UIView()
        headerView.addSubview(myLabel)
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell =  tableView.dequeueReusableCell(withIdentifier: "cellExpense", for: indexPath) as! ExpenseTableViewCell
        
        var currentExpense: Expense?
        
        if(segmentSortType.selectedSegmentIndex == 0) {
            //Per tipus de despesa
            switch indexPath.section
            {
            case 0:
                //Petrol
                currentExpense = _petrolExpenses[indexPath.row]
                cell.backgroundColor = UIColor.white//init(red: 239/255, green: 239/255, blue: 239/255, alpha: 1)
            case 1:
                //Tolls
                currentExpense = _tollExpenses[indexPath.row]
                cell.backgroundColor = UIColor.init(red: 187/255, green: 231/255, blue: 255/255, alpha: 0.5)
            case 2:
                //accomodation
                currentExpense = _accomodationExpenses[indexPath.row]
                cell.backgroundColor = UIColor.init(red: 255/255, green: 219/255, blue: 184/255, alpha: 0.5)
            case 3:
                //Transport
                currentExpense = _transportExpenses[indexPath.row]
                cell.backgroundColor = UIColor.init(red: 255/255, green: 202/255, blue: 204/255, alpha: 0.5)
            case 4:
                //Food
                currentExpense = _foodExpenses[indexPath.row]
                cell.backgroundColor = UIColor.init(red: 186/255, green: 255/255, blue: 199/255, alpha: 0.5)
            case 5:
                //Others
                currentExpense = _otherExpenses[indexPath.row]
                cell.backgroundColor = UIColor.init(red: 255/255, green: 203/255, blue: 251/255, alpha: 0.5)
            default:
                break
            }
            
            if let expense = currentExpense {
                cell.labelExpenseDesc.text = expense.ExpenseDescription
                //Date:
                if(Config.sharedInstance.dateFormat == .METRIC) {
                    cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(expense.ExpenseDate.today2StringNoTime())"
                } else {
                    cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(expense.ExpenseDate.today2StringNoTime2())"
                }
                //Spent:
                cell.labelSpent.text = "\(Translations.sharedInstance.getPrompt4Key("TripLocations_Spent")) \(expense.ExpenseValue)  \(expense.CurrencyUsed)"
                cell.labelLocation1.text = expense.Location1
            }
        } else {
            //Per data de la despesa
            if let expenses = _expensesByDate[indexPath.section] {
                 if(expenses.count > indexPath.row) {
                    currentExpense = expenses[indexPath.row]
                }
            }
            
            if let expense = currentExpense {
                cell.labelExpenseDesc.text = expense.ExpenseDescription
                //Date:
                if(Config.sharedInstance.dateFormat == .METRIC) {
                    cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(expense.ExpenseDate.today2StringNoTime())"
                } else {
                    cell.labelDate.text = "\(Translations.sharedInstance.getPrompt4Key("General_Date")) \(expense.ExpenseDate.today2StringNoTime2())"
                }
                //Spent:
                cell.labelSpent.text = "\(Translations.sharedInstance.getPrompt4Key("TripLocations_Spent")) \(expense.ExpenseValue)  \(expense.CurrencyUsed)"
                cell.labelLocation1.text = expense.Location1
                
                switch expense.ExpenseType {
                case .PETROL:
                    cell.backgroundColor = UIColor.white//init(red: 239/255, green: 239/255, blue: 239/255, alpha: 1)
                case .TOLLS:
                    cell.backgroundColor = UIColor.init(red: 187/255, green: 231/255, blue: 255/255, alpha: 0.5)
                case .ACCOMODATION:
                    cell.backgroundColor = UIColor.init(red: 255/255, green: 219/255, blue: 184/255, alpha: 0.5)
                case .TRANSPORT:
                    cell.backgroundColor = UIColor.init(red: 255/255, green: 202/255, blue: 204/255, alpha: 0.5)
                case .FOOD:
                    cell.backgroundColor = UIColor.init(red: 186/255, green: 255/255, blue: 199/255, alpha: 0.5)
                case .OTHERS:
                    cell.backgroundColor = UIColor.init(red: 255/255, green: 203/255, blue: 251/255, alpha: 0.5)
                }
            }
        }
       // cell.backgroundColor = UIColor.init(red: 255/255, green: 203/255, blue: 251/255, alpha: 1)
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath)
    {
        if editingStyle == .delete
        {
            //Eliminar Gasto - Està segur@ de querer eliminar este Gasto?
            let ac = UIAlertController(title: Translations.sharedInstance.getPrompt4Key("ExpensesViewController_deleteExpense"), message:Translations.sharedInstance.getPrompt4Key("ExpensesViewController_deleteExpenseDetail"), preferredStyle: .actionSheet)
            
            //Borrar
            let eliminar = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Delete"), style: .destructive, handler:
            { (alert) in
                
                //volem esborrar una Despesa
                var currentExpense: Expense?
                
                switch indexPath.section
                {
                case 0:
                    //Petrol
                    currentExpense = self._petrolExpenses[indexPath.row]
                case 1:
                    //Tolls
                    currentExpense = self._tollExpenses[indexPath.row]
                case 2:
                    //accomodation
                    currentExpense = self._accomodationExpenses[indexPath.row]
                case 3:
                    //Transport
                    currentExpense = self._transportExpenses[indexPath.row]
                case 4:
                    //Food
                    currentExpense = self._foodExpenses[indexPath.row]
                case 5:
                    //Others
                    currentExpense = self._otherExpenses[indexPath.row]
                default:
                    return
                }
                
                if let expense = currentExpense {
                    var bSuccess = false
                    var strError = ""
                    
                    //Finalment esborrem la despesa i la seva imatge
                    if(expense.ExpenseImagePath != "Expenses/DefaultExpense.jpg") {
                        (bSuccess,strError) = Tools.deleteFileAtDocumentDirWithName(expense.ExpenseImagePath)
                        
                        if(!bSuccess) {
                            //Error deleting Expense image
                            let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting image expense"), subtitle: strError , style: .warning)
                            banner.show()
                        }
                    }
                    
                    //finally we delete the expenses from the table itself
                    (bSuccess,strError) = SQLiteWrapper.sharedInstance.deleteRowsOnTable("Expenses", withCondition: "_rowid_ = \(expense.ID)")
                    
                    if(!bSuccess) {
                        //Error deleting Expense
                        let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting expense"), subtitle: strError , style: .warning)
                        banner.show()
                    } else {
                        switch indexPath.section
                        {
                        case 0:
                            //Petrol
                            self._petrolExpenses.remove(at: indexPath.row)
                        case 1:
                            //Tolls
                            self._tollExpenses.remove(at: indexPath.row)
                        case 2:
                            //accomodation
                            self._accomodationExpenses.remove(at: indexPath.row)
                        case 3:
                            //Transport
                            self._transportExpenses.remove(at: indexPath.row)
                        case 4:
                            //Food
                            self._foodExpenses.remove(at: indexPath.row)
                        case 5:
                            //Others
                            self._otherExpenses.remove(at: indexPath.row)
                        default:
                            return
                        }
                    }
                } else {
                    //Error deleting Expense
                    let banner = NotificationBanner(title: Translations.sharedInstance.getPrompt4Key("MyTripsViewController_error deleting expense"), subtitle: "Found nil" , style: .warning)
                    banner.show()
                }
                
                self.toggleEditing()
                self.tableExpenses.reloadData()
            })
            
            //Cancelar
            let cancel = UIAlertAction(title: Translations.sharedInstance.getPrompt4Key("General_Cancel"), style: .cancel) { (alert) in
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

