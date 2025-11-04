
import Foundation


//let baseUrl =  "http://18.130.101.98//api/" // DEV
let baseUrl =  "http://18.130.101.98/api/" // DEV

extension WebServices {
    
    enum EndPoint : String {
        case category = "cats"
        case images = "images"
        case image = "image"
        
        var path : String {
            
            let url = baseUrl
            return url + self.rawValue
        }
    }
}
