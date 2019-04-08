//
//  VehicleTableViewCell.swift
//  My Trip Assistant
//
//  Created by Txus C on 29.03.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit

class VehicleTableViewCell: UITableViewCell {

    @IBOutlet var imageVehiclePicture: UIImageView!
    @IBOutlet var labelVehicleName: UILabel!
    @IBOutlet var labelOdometer: UILabel!
    @IBOutlet var labelConsumption: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
