//
//  ImageZoomViewController.swift
//  MisRecetasDeCocina
//
//  Created by Txus C on 23.12.18.
//  Copyright © 2018 Nena Wapi Software Corp. All rights reserved.
//

import UIKit

class ImageZoomViewController: UIViewController,UIScrollViewDelegate
{
    @IBOutlet var image2View: UIImageView!
    @IBOutlet var scroll4ImageZoom: UIScrollView!
    
    var _image2Use: UIImage!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = UIColor(red: 255, green: 255, blue: 255, alpha: 0.0)
        
        scroll4ImageZoom.minimumZoomScale = 1.0
        scroll4ImageZoom.maximumZoomScale = 6.0
        self.image2View.image=_image2Use
        // Do any additional setup after loading the view.
        
        let aSelector : Selector = #selector(self.closeController)
        let tapGesture = UITapGestureRecognizer(target: self, action: aSelector)
        view.addGestureRecognizer(tapGesture)
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return image2View
    }

    @objc func closeController()
    {
            self.view.removeFromSuperview()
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
