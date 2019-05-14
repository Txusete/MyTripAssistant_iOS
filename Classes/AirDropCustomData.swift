//
//  AirDropCustomData.swift
//  My Trip Assistant
//
//  Created by Txus C on 13.05.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//
import Foundation
import UIKit

class AirDropCustomData: NSObject, UIActivityItemSource {
    
    var url: URL?
    var subject = ""
    
    init(withURL url: URL, andSubject subject:String){        
        self.url = url
        self.subject = subject
    }
    
    // called to fetch data after an activity is selected. you can return nil.
    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return self.url!
    }
    
    // called to determine data type. only the class of the return type is consulted. it should match what -itemForActivityType: returns later
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return self.url;
    }
    
    
    // if activity supports a Subject field. iOS 7.0
    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        return subject
    }
    
    // if activity supports preview image. iOS 7.0
    func activityViewController(_ activityViewController: UIActivityViewController, thumbnailImageForActivityType activityType: UIActivity.ActivityType?, suggestedSize size: CGSize) -> UIImage? {
        
        if (activityType == .airDrop) {
            return  UIImage(imageLiteralResourceName: "appIcon2_1024").resizeImageWith(newSize: size)
        }
        
        return nil
    }
    // UTI for item if it is an NSData. iOS 7.0. will be called with nil activity and then selected activity
//    func activityViewController(_ activityViewController: UIActivityViewController, dataTypeIdentifierForActivityType activityType: UIActivity.ActivityType?) -> String {
//        return typeIdentifier
//    }
  

}
