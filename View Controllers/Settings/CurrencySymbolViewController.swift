//
//  CurrencySymbolViewController.swift
//  Store Manager
//
//  Created by Txus C on 11/7/18.
//  Copyright © 2018 Avery Dennison. All rights reserved.
//

import UIKit
import Firebase

class CurrencySymbolViewController: UIViewController,UIPickerViewDelegate,UIPickerViewDataSource
{
    var _vcAddExpense: AddExpenseViewController?
    var _expense2Modify: Expense?
    var _dateCaller = DATE_CALLER.NEW_TRIP
    var _commonCurrencies = ["€","$","£","¥","kn","zł","kr","CHF","₽"]
    
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var pickerViewCurrencySymbols: UIPickerView!
    @IBOutlet var labelCommonlyUsed: UILabel!
    @IBOutlet var labelAllCurrencies: UILabel!
    @IBOutlet var pickerViewCommonCurrencySymbols: UIPickerView!
    
    let _astrLocales = Locale.availableIdentifiers.sorted { $0.localizedCaseInsensitiveCompare($1) == ComparisonResult.orderedAscending }
    
    override func viewDidLoad()
    {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        pickerViewCurrencySymbols.delegate=self
        pickerViewCurrencySymbols.dataSource=self
        
        pickerViewCommonCurrencySymbols.delegate=self
        pickerViewCommonCurrencySymbols.dataSource=self
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if(Config.GoogleAddsEnabled)
        {
            self.GoogleBannerView.isHidden = false
            self.loadGoogleAddBanner()
        }
        loadPrompts()
        selectValue4Picker()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)      
    }
    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_currencytitle")
    }
    // MARK: *************** Calculations *************
    func selectValue4Picker()
    {
        pickerViewCurrencySymbols.selectRow(getIndexOfCountryCode(), inComponent: 0, animated: true)
        pickerViewCommonCurrencySymbols.selectRow(getIndexOfCommonCurrency(), inComponent: 0, animated: true)
    }
    func getIndexOfCountryCode() -> Int
    {
        for i in 0 ..< _astrLocales.count
        {
            if(_astrLocales[i] == Config.sharedInstance.countryCode)
            {
                return i
            }
        }
        
        return 0
    }
    
    func getIndexOfCommonCurrency() -> Int
    {
        for i in 0 ..< _commonCurrencies.count
        {
            if(_commonCurrencies[i] == Config.sharedInstance.currencySymbol)
            {
                return i
            }
        }
        
        return 0
    }
    
    @objc func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/4042292108"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }
    // MARK: Delegates
    func numberOfComponents(in pickerView: UIPickerView) -> Int
    {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int
    {
        if(pickerView==pickerViewCurrencySymbols){
            return _astrLocales.count
        } else {
            return _commonCurrencies.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String?
    {
        if(pickerView==pickerViewCurrencySymbols){
            let numberFormatter = NumberFormatter()
            numberFormatter.locale = Locale(identifier: _astrLocales[row])
            
            return  _astrLocales[row] + " " + numberFormatter.currencySymbol
        } else {
            return _commonCurrencies[row]
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int)
    {
        if(pickerView==pickerViewCurrencySymbols){
            if(component == 0 )
            {
                if let vc = _vcAddExpense {
                    //from add expense
                    let numberFormatter = NumberFormatter()
                    numberFormatter.locale = Locale(identifier: _astrLocales[row])
                    vc._selectedCurrency = numberFormatter.currencySymbol

                    if(self._dateCaller == .MODIFY_EXPENSE) {
                        if self._expense2Modify != nil {
                            //estem modificant la moneda d'una despesa existent
                            self._expense2Modify?.CurrencyUsed = numberFormatter.currencySymbol
                            vc._expense2Modif = self._expense2Modify
                        }
                    }
                    //self.navigationController?.popViewController(animated: true)
                } else {
                    //from config screen
                    Config.sharedInstance.countryCode = _astrLocales[row]
                    
                    let numberFormatter = NumberFormatter()
                    numberFormatter.locale = Locale(identifier: _astrLocales[row])
                    
                    Config.sharedInstance.currencySymbol = numberFormatter.currencySymbol
                }
            }
        } else {
            if(component == 0 )
            {
                if let vc = _vcAddExpense {
                    //from add expense
                    vc._selectedCurrency = _commonCurrencies[row]
                    
                    if(self._dateCaller == .MODIFY_EXPENSE) {
                        if self._expense2Modify != nil {
                            //estem modificant la moneda d'una despesa existent
                            self._expense2Modify?.CurrencyUsed = _commonCurrencies[row]
                            vc._expense2Modif = self._expense2Modify
                        }
                    }
                   // self.navigationController?.popViewController(animated: true)
                } else {
                    //from config screen
                    //Config.sharedInstance.countryCode = _commonCurrencies[row]
                    Config.sharedInstance.currencySymbol = _commonCurrencies[row]
                }
            }
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */

}
