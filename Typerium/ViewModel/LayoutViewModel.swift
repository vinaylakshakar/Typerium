//
//  LayoutViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 28/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

class LayoutsViewModel {
    var layoutsCopy : [LayoutModel] = {
        if let instance = UserDefaults.standard.value(forKey: _APP_LAYOUTS) {
            let storedObject: Data = instance as! Data
            do {
                let decoder = JSONDecoder()
                let instance: [LayoutModel] = try decoder.decode([LayoutModel].self, from: storedObject)
                return instance
            } catch {
                return []
            }
        }
        else {
            return []
        }
    }()
    var layouts: [LayoutModel] = {
        if let instance = UserDefaults.standard.value(forKey: _APP_LAYOUTS) {
            let storedObject: Data = instance as! Data
            do {
                let decoder = JSONDecoder()
                let instance: [LayoutModel] = try decoder.decode([LayoutModel].self, from: storedObject)
                return instance
            } catch {
                return []
            }
        }
        else {
            return []
        }
    }()
    
    var filterInfo: [[String: String]] = []
    var selectedFilter : String = "All"
    
    func saveToDefaults() {
        do {
            let jsonEncoder = JSONEncoder()
            UserDefaults.standard.set(try jsonEncoder.encode(layouts), forKey: _APP_LAYOUTS)
            UserDefaults.standard.synchronize()
        }
        catch {
            print(error.localizedDescription)
        }
    }
}

extension LayoutsViewModel {
    func getAllLayouts(blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        _firebase.getAllLayouts { (isSuccess, layoutModelArr, message) in
            if isSuccess {
                guard let array = layoutModelArr as? [LayoutModel] else {
                    return
                }
                
                let sortedArray = array.sorted {
                    ($0.rank ?? 0) < ($1.rank ?? 0)
                }
                
                self.layouts = sortedArray
                self.layoutsCopy = self.layouts
                self.saveToDefaults()
                blockCompletedWithStatus(true)
            }
            else {
                blockCompletedWithStatus(false)
            }
        }
    }
}

extension LayoutsViewModel {
    func numberOfItems() -> Int {
        return layouts.count
    }
    
    func itemAtIndex(index: Int) -> LayoutInfoViewModel {
        return LayoutInfoViewModel(layoutInfo: layouts[index])
    }
    
    func getLayoutForId(_ id: String) -> LayoutInfoViewModel? {
        let layoutArr = layouts.filter({$0.id ?? "" == id})
        return layoutArr.first != nil ? LayoutInfoViewModel(layoutInfo: layoutArr.first!) : nil
    }
    
    func prepareFilterInfo(layoutArr: [LayoutModel]) {
        filterInfo.removeAll()
        let dic = ["All" : ""]
        filterInfo.append(dic)
        for layout in layoutArr {
            let valArr = filterInfo.filter({$0.keys.first ?? "" == layout.key ?? ""})
            if valArr.count == 0 {
                filterInfo.append([layout.key ?? "": layout.imageUrl ?? ""])
            }
        }
    }
    
    func getFilterCount() -> Int {
        if filterInfo.count == 0 {
            self.prepareFilterInfo(layoutArr: self.layouts)
        }
        
        return filterInfo.count
    }
    
    func filterItemAtIndex(index: Int) -> [String: String] {
        return filterInfo[index]
    }
}

struct LayoutInfoViewModel {
    let layoutInfo: LayoutModel!
}

extension LayoutInfoViewModel {
    var displayName: String {
        return layoutInfo.displayStr ?? ""
    }
    
    var subString: String {
        return layoutInfo.colorStr ?? ""
    }
    
    var imageUrl: String {
        return layoutInfo.imageUrl ?? ""
    }
    
    var heigh: Int {
        return layoutInfo.height ?? 0
    }
    
    var width: Int {
        return layoutInfo.width ?? 0
    }
    
    var id: String? {
        return layoutInfo.id
    }
    
    var key: String? {
        return layoutInfo.key
    }
}
