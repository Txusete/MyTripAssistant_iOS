//
//  Config.swift
//  Store Manager
//
//  Created by Txus C on 1/3/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//

import Foundation

class Config: NSObject
{
    static let sharedInstance = Config()
    //3e671ce086f2e40b6c5173a69dad09ab iphone7
    //94fe6e0a5d7234dbf5ad3e9a756d037a iphone4s
    //d60483e2da5a6dd1e98c1c4125c43fbd ipad2
    //92a03ffa24df9aab0ea8eb7412692c71 iphone10
    static let GoogleAddsTestDevice = ["d60483e2da5a6dd1e98c1c4125c43fbd","94fe6e0a5d7234dbf5ad3e9a756d037a","94fe6e0a5d7234dbf5ad3e9a756d037a","92a03ffa24df9aab0ea8eb7412692c71"]
    /// Show Google Adds or not
    static let GoogleAddsEnabled = true
    static var APP_LANGUAGE = LANGUAGE.ANY
  
    // Variables to save
    var distanceUnits = UNITS.METRIC
    var volumeUnits = UNITS.METRIC
    var dateFormat = UNITS.METRIC
    var currencySymbol = "$"
    var countryCode = "us_EN"
    /// In case we have a default trip selected, we can access the values here directly
    var currentTrip: Trip?
    
    let locationManager = LocationManager()
    
    ///Singleton
    fileprivate override init() {
        super.init()
        self.loadConfig()
    }
    
    ///Loads the current configuration from a text file (Config.txt) and stores the information on the struct variables
    func loadConfig()
    {
        let configFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Config.txt")
        
        if( FileManager.default.fileExists(atPath: configFile.path))
        {
            do				
            {
                if let fields = try Tools.arrayFromContentsOfFileWithName(configFile, andSeparator: "\n")
                {
                    for item in fields
                    {
                        if( item.contains("=") )
                        {
                            let values = item.components(separatedBy: "=")
                            let value0 = values[0].trimmingCharacters(in: CharacterSet.whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\t\r"))
                            let value1 = values[1].trimmingCharacters(in: CharacterSet.whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\t\r"))
                            
                            switch (value0)
                            {
                                case "Distance Units":
                                    self.distanceUnits = Tools.toUNITFromString(value1)
                                case "Volume Units":
                                    self.volumeUnits = Tools.toUNITFromString(value1)
                                case "Date Format":
                                    self.dateFormat = Tools.toUNITFromString(value1)
                                case "Language":
                                    Config.APP_LANGUAGE = Tools.toLanguageFromString(Language: value1)
                                case "Currency Symbol":
                                    self.currencySymbol = value1
                                case "Currency Symbol And Country Code":
                                    self.countryCode = value1
                                break
                            default:
                                break
                            }
                        }
                    }
                }
            }
            catch let ohNo as NSError
            {
                print("Error while reading config file: " + ohNo.localizedDescription)
            }
        }
    }
    
    ///saves the current config into a text file (Config.txt)
    func saveConfig()
    {
        let configFile = Tools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Config.txt")
        
        var writeString = "Distance Units = \(Tools.toStringFromUNIT(distanceUnits))\n"
        writeString += "Volume Units = \(Tools.toStringFromUNIT(volumeUnits))\n"
        writeString += "Date Format = \(Tools.toStringFromUNIT(dateFormat))\n"
        writeString += "Language = \(Tools.toStringFromLanguage(Language: Config.APP_LANGUAGE))\n"
        writeString += "Currency Symbol = \(self.currencySymbol)\n"
        writeString += "Currency Symbol And Country Code = \(self.countryCode)\n"
        
        do
        {
            try writeString.write(to: configFile, atomically: false, encoding: String.Encoding.utf8)
        }
        catch let ohNo as NSError
        {
            print("Error while saving the config.txt file: " + ohNo.localizedDescription)
        }
    }
    
    func getDistanceUnit() -> String {
        
        switch self.distanceUnits {
        case .METRIC:
            return "Km"
        case .IMPERIAL:
            return "mi"
        }
    }
    
    func getVolumeUnit() -> String {
        switch self.volumeUnits {
        case .METRIC:
            return "l"
        case .IMPERIAL:
            return "gal"
        }
    }
    
    func getConsumptionUnits(forSingleUnit singleUnit:Bool) -> String {
        if(self.distanceUnits == .METRIC && self.volumeUnits == .METRIC) {
            return  singleUnit ? "l/Km" : "l/100Km"
        } else if (self.distanceUnits == .METRIC && self.volumeUnits == .IMPERIAL) {
            return  singleUnit ? "gal/KM" : "gal/100Km"
        } else if (self.distanceUnits == .IMPERIAL && self.volumeUnits == .IMPERIAL) {
            return  singleUnit ? "gal/mi" : "gal/100mi"
        } else if (self.distanceUnits == .IMPERIAL && self.volumeUnits == .METRIC) {
            return  singleUnit ? "l/mi" : "l/100mi"
        } else {
            return singleUnit ? "l/Km" : "l/100Km"
        }
    }
    
}
