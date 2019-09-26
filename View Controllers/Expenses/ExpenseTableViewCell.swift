//
//  ExpenseTableViewCell.swift
//  My Trip Assistant
//
//  Created by Txus C on 11.04.19.
//  Copyright © 2019 NenaWapiCorp. All rights reserved.
//

import UIKit

class ExpenseTableViewCell: UITableViewCell {

    @IBOutlet var labelExpenseDesc: UILabel!
    @IBOutlet var labelDate: UILabel!
    @IBOutlet var labelSpent: UILabel!
    @IBOutlet var labelLocation1: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        
        labelDate.text = ""
        labelSpent.text = ""
        labelLocation1.text = ""
        labelExpenseDesc.text = ""
    }
    
}
