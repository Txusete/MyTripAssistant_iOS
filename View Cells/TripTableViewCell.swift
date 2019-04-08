//
//  TripTableViewCell.swift
//  My Trip Assistant
//
//  Created by Txus C on 08.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit

class TripTableViewCell: UITableViewCell {

    @IBOutlet var imageTripPicture: UIImageView!
    @IBOutlet var labelTripName: UILabel!
    @IBOutlet var labelDate: UILabel!
    @IBOutlet var labelTotalSpent: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
