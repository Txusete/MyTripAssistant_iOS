//
//  SelectDateViewController.swift
//  My Trip Assistant
//
//  Created by Txus C on 02.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit
import FSCalendar
import Firebase

class SelectDateViewController: UIViewController,FSCalendarDelegate,FSCalendarDataSource, FSCalendarDelegateAppearance {

    var _vcAddTrip: AddTripViewController?
    var _trip2Modify: Trip?
    var _vcCurrentTrip: CurrentTripViewController?
    var _vcAddExpense: AddExpenseViewController?
    var _expense2Modify: Expense?
    var _dateCaller = DATE_CALLER.NEW_TRIP
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet weak var calendar: FSCalendar!
    @IBOutlet weak var calendarHeightConstraint: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        calendar.select(calendar.today!)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if(Config.GoogleAddsEnabled) {
            self.loadGoogleAddBanner()
        }
        
        loadPrompts()
        calendar.delegate = self
    }
    
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("SelectDateViewController_title")
    }
    // MARK: *************** Calculations **************
    func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/6295374798"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }

    // MARK: ***************** Calendar delegates ********************
    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool)
    {
        self.calendarHeightConstraint.constant = bounds.height
        self.view.layoutIfNeeded()
    }
    
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition)
    {
        if let vc = _vcAddTrip {
            vc._startDate = date
            
            if(self._dateCaller == .EDIT_TRIP) {
                if self._trip2Modify != nil {
                    //estem modificant la data d'un trip existent
                    vc._vcCurrentTrip = self._vcCurrentTrip
                    self._trip2Modify?.TripStartDate = date
                    vc._trip2Modify = self._trip2Modify
                }
            }
            self.navigationController?.popViewController(animated: true)
        } else if let vc = _vcAddExpense {
            vc._selectedDate = date
            if(self._dateCaller == .MODIFY_EXPENSE) {
                if self._expense2Modify != nil {
                    //estem modificant la data d'una despesa existent
                    self._expense2Modify?.ExpenseDate = date
                    vc._expense2Modif = self._expense2Modify
                }
            }
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, borderDefaultColorFor date: Date) -> UIColor?
    {
//        var bFound = false
//
//        (bFound,_) = self.checkIfDayHasData(Tools.dateToStringyyyyMMdd(date))
//        if(bFound)
//        {
//            return UIColor.red
//        }
        
        return appearance.borderDefaultColor
    }
    
    func calendarCurrentPageDidChange(_ calendar: FSCalendar)
    {
       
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
