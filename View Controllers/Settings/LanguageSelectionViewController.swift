//
//  LanguageSelectionViewController.swift
//  
//
//  Created by Txus C on 02.01.19.
//

import UIKit

class LanguageSelectionViewController: UIViewController,UIPickerViewDelegate,UIPickerViewDataSource
{
    @IBOutlet var pickerLanguages: UIPickerView!
    
    var _languages: [String] = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        pickerLanguages.delegate=self
        pickerLanguages.dataSource=self
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if( Config.APP_LANGUAGE == .ANY)
        {
            Config.APP_LANGUAGE = .ENGLISH
        }
        
        loadPrompts()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        switch Config.APP_LANGUAGE {
        case .CATALAN:
            pickerLanguages.selectRow(0, inComponent: 0, animated: true)
        case .ENGLISH:
            pickerLanguages.selectRow(1, inComponent: 0, animated: true)
        case.GERMAN:
            pickerLanguages.selectRow(2, inComponent: 0, animated: true)
        case .SPANISH:
            pickerLanguages.selectRow(3, inComponent: 0, animated: true)
        default:
            pickerLanguages.selectRow(1, inComponent: 0, animated: true)
            break
        }
    }

    // MARK: ************** Load Prompts  ********************
    func loadPrompts()
    {
        self.title = Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language title")
        
        _languages.removeAll()
       
        _languages.append(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language catalan"))
        _languages.append(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language english"))
        _languages.append(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language german"))
        _languages.append(Translations.sharedInstance.getPrompt4Key("SettingsTableViewController_language spanish"))
    }
    
    
    // MARK: ************** Datepicker  ********************
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return _languages.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return _languages[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        
        Config.APP_LANGUAGE = Tools.toLanguageFromString(Language: _languages[row])
        Config.sharedInstance.saveConfig()            
        
         self.navigationController?.popViewController(animated: true)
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
