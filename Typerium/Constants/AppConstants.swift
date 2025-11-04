//
//  AppConstants.swift
//  Typerium
//
//  Created by Mohit Kumar on 20/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

typealias blockCompletedWithStatus = (Bool) -> Void
typealias blockCompletedWith = (Bool, String) -> Void
typealias completionHandlerWithResponseData = (Bool, Any?, String) -> Void

let _APP_DELEGATE   =   UIApplication.shared.delegate as! AppDelegate
let _APP_MANAGER    =   AppManager.shared
let _firebase       =   Firebase.shared
var _USER_INFO      =   UserProfileInfoModel.shared
let _APP_ALERT      =   AlertView.shared

//Device Type
let IPAD: Bool    =   (UIDevice.current.userInterfaceIdiom == .pad)
let IPHONE: Bool  =   (UIDevice.current.userInterfaceIdiom == .phone)

let _PLATFORM       =   "iOS"
var _APP_VERSION:String { return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String }
var _iOS_VERSION:String { return UIDevice.current.systemVersion }
var _DEVICE_ID:String   { return _APP_MANAGER.deviceUniqueKey }
//var _FCM_TOKEN:String   { return UserDefaults.standard.value(forKey: _fcmToken) as! String }

enum LoginType: String {
    case GOOGLE = "GOOGLE"
    case EMAIL_BASED = "EMAIL_BASED"
    case FACEBOOK = "FACEBOOK"
    case APPLE = "APPLE"
}

enum AppStoryboard : String {
    case WalkThrough = "Walkthrough"
    case PreLogIn = "PreLogIn"
    case Profile  = "Profile"
    case Home     = "Home"
    case Menu     = "Menu"
    case Edit     = "Edit"
    case None     = "none"
}

enum MessageType {
    case error
    case success
    case none
}

enum AlertScreenType {
    case WithNormalNaigation
    case WithLargeTitleTextNavigation
    case WithoutNavigation
    case ProfileAlert
    case None
}

enum AlertType {
    case nomal
    case progress
    case None
}

enum WebViewType : String {
    case Terms_Privacy = "TERMS_&_PRIVACY"
    case PRIVACY_POLICY = "PRIVACY_POLICY"
    case Security = "SECURITY"
    case Help = "HELP"
    case About = "ABOUT"
}

enum TemplateEnum: Int, CaseIterable{
    case simpleTextTemplate = 0
    case quotesTemplate = 1
    case Pictograms = 2
    case topBottomImage = 3
    case multiLineTemplate = 4
    case stylish = 5
    case time_To_Shine = 6
    case storms_Coming = 7
    case fresh_Fruit_Juice = 8
    case style = 9
    case wanted = 10
    case friends_Forever = 11
    case stranger = 12
    case harder = 13
    
    case writeTemplate = 1011
}

enum TemplateListEnum: Int, CaseIterable {
    case stylish = 0, simpleTextTemplate, multiLineTemplate, time_To_Shine, storms_Coming, fresh_Fruit_Juice, style, wanted, friends_Forever, stranger, harder
    
    var templateEnumValue: Int{
        switch self {
        case .simpleTextTemplate:
            return 0
        case .multiLineTemplate:
            return 4
        case .stylish:
            return 5
        case .time_To_Shine:
            return 6
        case .storms_Coming:
            return 7
        case .fresh_Fruit_Juice:
            return 8
        case .style:
            return 9
        case .wanted:
            return 10
        case .friends_Forever:
            return 11
        case .stranger:
            return 12
        case .harder:
            return 13
        }
    }
    
    var tempImg: UIImage{
        switch self {
        case .simpleTextTemplate:
            return UIImage(named: "daniel")!
        case .multiLineTemplate:
            return UIImage(named: "slickLabel")!
        case .stylish:
            return UIImage(named: "stylish")!
        case .time_To_Shine:
            return UIImage(named: "time_To_Shine")!
        case .storms_Coming:
            return UIImage(named: "storms_Coming")!
        case .fresh_Fruit_Juice:
            return UIImage(named: "fresh_Fruit_Juice")!
        case .style:
            return UIImage(named: "style")!
        case .wanted:
            return UIImage(named: "wanted")!
        case .friends_Forever:
            return UIImage(named: "friends_Forever")!
        case .stranger:
            return UIImage(named: "stranger")!
        case .harder:
            return UIImage(named: "harder")!
        }
    }
    var tempSelectedImg: UIImage{
        switch self {
        case .simpleTextTemplate:
            return UIImage(named: "danielSelected")!
        case .multiLineTemplate:
            return UIImage(named: "slickLabelSelected")!
        case .stylish:
            return UIImage(named: "stylishSelected")!
        case .time_To_Shine:
            return UIImage(named: "time_To_Shine_Selected")!
        case .storms_Coming:
            return UIImage(named: "storms_Coming_Selected")!
        case .fresh_Fruit_Juice:
            return UIImage(named: "fresh_Fruit_Juice_Selected")!
        case .style:
            return UIImage(named: "style_Selected")!
        case .wanted:
            return UIImage(named: "wanted_Selected")!
        case .friends_Forever:
            return UIImage(named: "friends_Forever_Selected")!
        case .stranger:
            return UIImage(named: "stranger_Selected")!
        case .harder:
            return UIImage(named: "harder_Selected")!
        }
    }
}

enum SubTemplateForSimpleText{
    enum TempType: Int {
        case sigleLine
        case multipleLine
    }
    
    enum SubType : Int {
        case simple = 0
        case boarder
        case underLine
        case boarder_underLine
        
        var value: Int{
            switch self {
            case .simple:
                return 0
            case .boarder:
                return 1
            case .underLine:
                return 2
            case .boarder_underLine:
                return 3

            }
        }
    }
    case temp(type: TempType, subType: SubType)
    
    func getType() -> Int {
        switch self {
        case let .temp(type, _) :
            return type.rawValue
        }
    }
    
    func subType() -> Int {
        switch self {
        case let .temp(_, subType) :
            return subType.rawValue
        }
    }
    
}

enum subTempForDaniel: Int, CaseIterable {
    case defaultTemp = 0, largeLineOne, extraLine, singleLine
}

enum SubTempForStylish: Int, CaseIterable {
    case temp1 = 0, temp2, temp3, temp4
    
    var imageName: NSMutableAttributedString{
        switch self{
        case .temp1:
            return getStringFromImage(name: "stylishImg1")
        case .temp2:
            return getStringFromImage(name: "stylishImg2")
        case .temp3:
            return getStringFromImage(name: "stylishImg3")
        case .temp4:
            return getStringFromImage(name: "stylishImg1")
        }
    }
    
    var tempWidth: CGFloat{
        switch self {
        case .temp1:
            return 250
        case .temp2:
            return 250
        case .temp3:
            return 250
        case .temp4:
            return 200
        }
    }
}

enum SlickLabelSubTemplate: Int, CaseIterable {
    case temp1 = 0, temp2, temp3, temp4, temp5, temp6, temp7, temp8, temp9, temp10, temp11, temp12, temp13, temp14, temp15, temp16
    
    var fontName: String{
        switch self {
        case .temp1:
            return "Arquitecta-Light"
        case .temp2:
            return "Arquitecta-Medium"
        case .temp3:
            return "Arquitecta-Bold"
        case .temp4:
            return "Arquitecta-Black"
        case .temp5:
            return "Arquitecta-Light"
        case .temp6:
            return "Arquitecta-Medium"
        case .temp7:
            return "Arquitecta-Bold"
        case .temp8:
            return "Arquitecta-Black"
        case .temp9:
            return "Arquitecta-Light"
        case .temp10:
            return "Arquitecta-Medium"
        case .temp11:
            return "Arquitecta-Bold"
        case .temp12:
            return "Arquitecta-Black"
        case .temp13:
            return "Arquitecta-Light"
        case .temp14:
            return "Arquitecta-Medium"
        case .temp15:
            return "Arquitecta-Bold"
        case .temp16:
            return "Arquitecta-Black"
        }
    }
    
    var fontSize: CGFloat{
        switch self {
        case .temp1:
            return 18
        case .temp2:
            return 18
        case .temp3:
            return 18
        case .temp4:
            return 18
        case .temp5:
            return 11
        case .temp6:
            return 11
        case .temp7:
            return 11
        case .temp8:
            return 11
        case .temp9:
            return 13
        case .temp10:
            return 13
        case .temp11:
            return 13
        case .temp12:
            return 13
        case .temp13:
            return 15
        case .temp14:
            return 15
        case .temp15:
            return 15
        case .temp16:
            return 15
        }
    }
}

func delay(_ delay:Double, closure:@escaping ()->()) {
    DispatchQueue.main.asyncAfter(
        deadline: DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC), execute: closure)
}
