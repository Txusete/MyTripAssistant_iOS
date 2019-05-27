//
//  LocationManager.swift
//  My Trip Assistant
//
//  Created by Txus C on 13.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import Foundation
import CoreLocation

class LocationManager: NSObject {
    
    private let locationManager = CLLocationManager()
    weak var delegate:LocationManagerDelegate?
    
    public var currentLocation: CLLocation? {
        return self.locationManager.location
    }
    
    override init() {
        super.init()
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
        self.locationManager.requestWhenInUseAuthorization()
    }
    
    
    /// Given a location, we try to return the Placemark (Human readable description of that location)
    ///
    /// - Parameters:
    ///   - location: Location to translate into Placemark
    ///   - completion: What to do when completed?
    fileprivate func getRawPlace(for location: CLLocation,
                  completion: @escaping (CLPlacemark?) -> Void) {
        
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            
            guard error == nil else {
                print("*** Error in \(#function): \(error!.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let placemark = placemarks?[0] else {
                print("*** Error in \(#function): placemark is nil")
                completion(nil)
                return
            }
            
            completion(placemark)
        }
    }
    
    /// We return the current location translated into human readable string
    ///
    /// - Parameter location: Information about where do we want to use the location returned by the delegate
    func getCurrentPlaceForLocation(_ location:DELEGATE_REASON) {
        var strPlace = ""
        if let currentLoc = self.currentLocation {
            self.getRawPlace(for: currentLoc) { placemark in
                guard let placemark = placemark else { self.delegate?.LocationManagerFinishedLoadingData(reason: .ERROR, withObject: strPlace); return }
                
                var output = ""
                if let street = placemark.thoroughfare{
                    output = "\(street) "
                }
                if let substreet = placemark.subThoroughfare{
                    output = output + "\(substreet),"
                }
                if let postal = placemark.postalCode{
                    output = output + "\(postal) "
                }
                if let town = placemark.locality {
                    output = output + "\(town),"
                }
                if let state = placemark.administrativeArea {
                    output = output + "\(state),"
                }
                if let country = placemark.country {
                    output = output + "\(country)"
                }
                strPlace = output
                
                if(strPlace == "") {
                    self.delegate?.LocationManagerFinishedLoadingData(reason: .ERROR, withObject: strPlace)
                } else {
                    if(location == .USER_LOCATION){
                        self.delegate?.LocationManagerFinishedLoadingData(reason: location, withObject: placemark.location)
                    } else {
                        self.delegate?.LocationManagerFinishedLoadingData(reason: location, withObject: strPlace)
                    }
                }
            }
        } else {
            self.delegate?.LocationManagerFinishedLoadingData(reason: .ERROR, withObject: strPlace)
        }
    }
    
    /// Given a string that represents a location, we return a Location object that represents that string
    ///
    /// - Parameters:
    ///   - name: Human readable address to convernt
    ///   - completion: What to do when finished?
    fileprivate func getRawLocationForPlaceCalled(_ name: String,
                     completion: @escaping(CLLocation?) -> Void) {
        
        let geocoder = CLGeocoder()
        geocoder.geocodeAddressString(name) { placemarks, error in
            
            guard error == nil else {
                print("*** Error in \(#function): \(error!.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let placemark = placemarks?[0] else {
                print("*** Error in \(#function): placemark is nil")
                completion(nil)
                return
            }
            
            guard let location = placemark.location else {
                print("*** Error in \(#function): placemark is nil")
                completion(nil)
                return
            }
            
            completion(location)
        }
    }
    
    func getLocationForPlaceCalled(_ name: String, andExpense expense:Expense) {
        self.getRawLocationForPlaceCalled(name) { location in
            guard let location = location else { self.delegate?.LocationManagerFinishedLoadingData(reason: .ERROR, withObject: ""); return }
            
            var place = Place()
            place.Location = location
            place.Expens = expense
            place.Description = name
            
            self.delegate?.LocationManagerFinishedLoadingData(reason: .LOCATION_OBJECT, withObject: place)
        }
    }
}


// MARK: - Core Location Delegate
extension LocationManager: CLLocationManagerDelegate {
    
    
    func locationManager(_ manager: CLLocationManager,
                         didChangeAuthorization status: CLAuthorizationStatus) {
        
        switch status {            
        case .notDetermined         : print("notDetermined")        // location permission not asked for yet
        case .authorizedWhenInUse   : print("authorizedWhenInUse")  // location authorized
        case .authorizedAlways      : print("authorizedAlways")     // location authorized
        case .restricted            : print("restricted")           // TODO: handle
        case .denied                : print("denied")               // TODO: handle
        default: print("unknown")
        }
    }
}

//MARK: ************ DELEGATE ***************
protocol LocationManagerDelegate: class
{
    func LocationManagerFinishedLoadingData(reason: DELEGATE_REASON, withObject a_item: Any?)
}
