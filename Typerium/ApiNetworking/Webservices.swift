
import Foundation
import SwiftyJSON
import Alamofire

enum WebServices { }

extension NSError {
    
    convenience init(localizedDescription : String) {
        self.init(domain: "AppNetworkingError", code: 0, userInfo: [NSLocalizedDescriptionKey : localizedDescription])
    }
    
    convenience init(code : Int, localizedDescription : String) {
        self.init(domain: "AppNetworkingError", code: code, userInfo: [NSLocalizedDescriptionKey : localizedDescription])
    }
}

extension WebServices {
    
    // MARK:- Common POST API
    //=======================
    static func commonPostAPI(parameters: JSONDictionary,
                              endPoint: EndPoint,
                              loader: Bool = true,
                              success : @escaping SuccessResponse,
                              failure : @escaping FailureResponse) {
//                CommonFunctions.showLoader()
        AppNetworking.POST(endPoint: endPoint.path, parameters: parameters, loader: loader, success: { (json) in
            success(json)
        }) { (error) in
            failure(error)
        }
    }
    
    static func commonPostAPIWithJson(parameters: JSONDictionary,
                                      endPoint: EndPoint,
                                      loader: Bool = true,
                                      success : @escaping SuccessResponse,
                                      failure : @escaping FailureResponse) {
//                CommonFunctions.showLoader()
        AppNetworking.POSTRequestWithJson(endPoint: endPoint.path, parameters: parameters, loader: loader, success: { (json) in
            success(json)
        }) { (error) in
            failure(error)
        }
    }
    
    static func commonGetAPI(parameters: JSONDictionary,
                             endPoint: EndPoint,
                             loader: Bool = true,
                             success : @escaping SuccessResponse,
                             failure : @escaping FailureResponse) {
//                CommonFunctions.showLoader()
        AppNetworking.GET(endPoint: endPoint.path, parameters: parameters, loader: loader, success: { (json) in
            success(json)
        }) { (error) in
            failure(error)
        }
    }
    
    static func commonGetStringAPI(parameters: JSONDictionary,
                                   endPoint: String,
                                   loader: Bool = true,
                                   success : @escaping SuccessResponse,
                                   failure : @escaping FailureResponse) {
//                CommonFunctions.showLoader()
        AppNetworking.GET(endPoint: endPoint, parameters: parameters, loader: loader, success: { (json) in
            success(json)
        }) { (error) in
            failure(error)
        }
    }
    
    static func getDataUsingStringUrl(parameters: JSONDictionary,
                        endPoint: String,
                        success : @escaping SuccessResponse,
                        failure : @escaping FailureResponse){
        commonGetStringAPI(parameters: parameters, endPoint: endPoint, success: { (json) in
            if json["code"].stringValue != "200"{
                failure(NSError(localizedDescription: "No Data found"))
            }else{
                success(json)
            }
        }) { (error) -> (Void) in
            failure(error)
        }
    }
    
    static func getData(parameters: JSONDictionary,
                        endPoint: EndPoint,
                        success : @escaping SuccessResponse,
                        failure : @escaping FailureResponse){
        commonGetAPI(parameters: parameters, endPoint: endPoint, success: { (json) in
            if json["code"].stringValue != "200"{
                failure(NSError(localizedDescription: "No Data found"))
            }else{
                success(json)
            }
        }) { (error) -> (Void) in
            failure(error)
        }
    }
    
    static func postData(parameters: JSONDictionary,
                         endPoint: EndPoint,
                         loader: Bool = true,
                         success : @escaping SuccessResponse,
                         failure : @escaping FailureResponse)  {
        commonPostAPIWithJson(parameters: parameters, endPoint: endPoint,loader: loader, success: { (json) in
            if json["code"].stringValue != "200"{
                failure(NSError(localizedDescription: json["message"].stringValue))
            }else{
                success(json)
            }
        }) { (error) -> (Void) in
            failure(error)
        }
    }
    
    
}
