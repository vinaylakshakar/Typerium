

import Foundation
import SwiftyJSON
import Alamofire
import Photos

typealias JSONDictionary = [String : Any]
typealias JSONDictionaryArray = [JSONDictionary]
typealias SuccessResponse = (_ json : JSON) -> ()
typealias FailureResponse = (NSError) -> (Void)
typealias ResponseMessage = (_ message : String) -> ()
typealias DownloadData = (_ data : Data) -> ()
typealias UploadFileParameter = (fileName: String, key: String, data: Data, mimeType: String)
let appKey = "w2YjdJRzfDfRgjcmVMcvv2fi0E2lg2D3d6vQjE6q8srJHcpE6SvO13j3a2A3dxi"

extension Notification.Name {
    static let NotConnectedToInternet = Notification.Name("NotConnectedToInternet")
}

enum AppNetworking {
    
    static func POST(endPoint : String,
                     parameters : JSONDictionary = [:],
                     headers : HTTPHeaders = [:],
                     loader : Bool = true,
                     success : @escaping (JSON) -> Void,
                     failure : @escaping (NSError) -> Void) {
        var header = headers
//        header["token"] = "\(UserModel.main.token)"
        makeRequestForJson(URLString: endPoint, httpMethod: .post, parameters: parameters, headers: header, loader: loader, success: success, failure: failure)
    }
    
    static func POSTRequestWithJson(endPoint : String,
                     parameters : JSONDictionary = [:],
                     headers : HTTPHeaders = [:],
                     loader : Bool = true,
                     success : @escaping (JSON) -> Void,
                     failure : @escaping (NSError) -> Void) {
        
        var header = headers
//        header["token"] = "\(UserModel.main.token)"
        makeRequestForJson(URLString: endPoint, httpMethod: .post, parameters: parameters, headers: header, loader: loader, success: success, failure: failure)
    }
    
    static func POSTWithFiles(endPoint : String,
                              parameters : [String : Any] = [:],
                              files : [UploadFileParameter] = [],
                              headers : HTTPHeaders = [:],
                              loader : Bool = true,
                              success : @escaping (JSON) -> Void,
                              failure : @escaping (NSError) -> Void) {
        makeRequest(URLString: endPoint, httpMethod: .post, parameters: parameters, headers: headers, loader: loader, success: success, failure: failure)
    }
    
    static func GET(endPoint : String,
                    parameters : JSONDictionary = [:],
                    headers : HTTPHeaders = [:],
                    loader : Bool = true,
                    success : @escaping (JSON) -> Void,
                    failure : @escaping (NSError) -> Void) {
        var header = headers
//        header["token"] = "\(UserModel.main.token)"
        makeRequest(URLString: endPoint, httpMethod: .get, parameters: parameters, encoding: URLEncoding.queryString, headers: header, loader: loader, success: success, failure: failure)
    }
    
    static func PUT(endPoint : String,
                    parameters : JSONDictionary = [:],
                    headers : HTTPHeaders = [:],
                    loader : Bool = true,
                    success : @escaping (JSON) -> Void,
                    failure : @escaping (NSError) -> Void) {
        
        makeRequest(URLString: endPoint, httpMethod: .put, parameters: parameters, headers: headers, loader: loader, success: success, failure: failure)
    }
    
    static func PATCH(endPoint : String,
                      parameters : JSONDictionary = [:],
                      encoding: URLEncoding = URLEncoding.httpBody,
                      headers : HTTPHeaders = [:],
                      loader : Bool = true,
                      success : @escaping SuccessResponse,
                      failure : @escaping FailureResponse) {
        
        makeRequest(URLString: endPoint, httpMethod: .patch, parameters: parameters, encoding: encoding, headers: headers, loader: loader, success: success, failure: failure)
    }
    
    static func DELETE(endPoint : String,
                       parameters : JSONDictionary = [:],
                       headers : HTTPHeaders = [:],
                       loader : Bool = true,
                       success : @escaping (JSON) -> Void,
                       failure : @escaping (NSError) -> Void) {
        
        makeRequest(URLString: endPoint, httpMethod: .delete, parameters: parameters, headers: headers, loader: loader, success: success, failure: failure)
    }
    
    private static func makeRequest(URLString : String,
                                httpMethod : HTTPMethod,
                                parameters : JSONDictionary = [:],
                                encoding: URLEncoding = URLEncoding.default,
                                headers : HTTPHeaders = [:],
                                loader : Bool = true,
                                success : @escaping (JSON) -> Void,
                                failure : @escaping (NSError) -> Void) {
        let updatedHeaders : HTTPHeaders = headers
        
    
        
        
        AF.request(URLString, method: httpMethod, parameters: parameters, encoding: encoding, headers: updatedHeaders).responseJSON { (response) in
            
//            if loader {CommonFunctions.hideLoader()  }
            
            print("===================== METHOD =========================")
            print(httpMethod)
            print("===================== ENCODING =======================")
            print(encoding)
            print("===================== URL STRING =====================")
            print(URLString)
            print("===================== HEADERS ========================")
            print(headers)
            print("===================== PARAMETERS =====================")
            print(parameters.description)
            
            switch(response.result) {
            case .success(let value):
                print("===================== RESPONSE =======================")
                print(JSON(value))
                
                let json = JSON(value)
                success(json)
                
            case .failure(let e):
                print("===================== FAILURE =======================")
                print(e.localizedDescription)
//                print(String(data: response.data!, encoding: String.Encoding.utf8) ?? "")
//                if loader { CommonFunctions.hideLoader() }
                if (e as NSError).code == NSURLErrorNotConnectedToInternet {
                    
                    NotificationCenter.default.post(name: .NotConnectedToInternet, object: nil)
                    
                    failure(e as NSError)
                    
                } else {
                    failure(e as NSError)
                }
            }
        }
    }
    
    
    private static func makeRequestForJson(URLString : String,
                                    httpMethod : HTTPMethod,
                                    parameters : JSONDictionary = [:],
                                    encoding: JSONEncoding = JSONEncoding.default,
                                    headers : HTTPHeaders = [:],
                                    loader : Bool = true,
                                    success : @escaping (JSON) -> Void,
                                    failure : @escaping (NSError) -> Void) {
        let updatedHeaders : HTTPHeaders = headers
        
        
        
        AF.request(URLString, method: httpMethod, parameters: parameters, encoding: encoding, headers: updatedHeaders).responseJSON { (response) in
            
//            if loader {CommonFunctions.hideLoader()  }
            
            print("===================== METHOD =========================")
            print(httpMethod)
            print("===================== ENCODING =======================")
            print(encoding)
            print("===================== URL STRING =====================")
            print(URLString)
            print("===================== HEADERS ========================")
            print(headers)
            print("===================== PARAMETERS =====================")
            print(parameters.description)
            
            switch(response.result) {
            case .success(let value):
                print("===================== RESPONSE =======================")
                print(JSON(value))
                
                let json = JSON(value)
                success(json)
                
            case .failure(let e):
                print("===================== FAILURE =======================")
                print(e.localizedDescription)
                if let val = response.data{
                    print(String(data: val, encoding: String.Encoding.utf8))
                }
//                if loader { CommonFunctions.hideLoader() }
                if (e as NSError).code == NSURLErrorNotConnectedToInternet {
                    
                    NotificationCenter.default.post(name: .NotConnectedToInternet, object: nil)
                    
                    failure(e as NSError)
                    
                } else {
                    failure(e as NSError)
                }
            }
        }
    }
    
    
//    func makeRequestForRawData(url: String,endPoint : String,loader : Bool = true,
//                               parameters : JSONDictionary = [:],
//    success : @escaping (JSON) -> Void,
//    failure : @escaping (NSError) -> Void) {
//        var request = URLRequest(url: URL(string: url)!)
//        request.httpMethod = HTTPMethod.post.rawValue
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        let pjson = parameters.toJSONString(prettyPrint: false)
//        let data = (pjson?.data(using: .utf8))! as Data
//
//        request.httpBody = data
//
//        Alamofire.request(request).responseJSON { (response) in
//
//
//            switch(response.result) {
//            case .success(let value):
//                print("===================== RESPONSE =======================")
//                print(JSON(value))
//
//                let json = JSON(value)
//                success(json)
//
//            case .failure(let e):
//                print("===================== FAILURE =======================")
//                print(e.localizedDescription)
//                print(String(data: response.data!, encoding: String.Encoding.utf8))
//                if loader { CommonFunctions.hideLoader() }
//                if (e as NSError).code == NSURLErrorNotConnectedToInternet {
//
//                    NotificationCenter.default.post(name: .NotConnectedToInternet, object: nil)
//
//                    failure(e as NSError)
//
//                } else {
//                    failure(e as NSError)
//                }
//            }
//
//        }
//    }

}
