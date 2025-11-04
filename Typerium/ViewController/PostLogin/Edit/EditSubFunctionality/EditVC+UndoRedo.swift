//
//  EditVC+UndoRedo.swift
//  Typerium
//
//  Created by Admin on 30/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension EditVC{
    
    func modifyPerson(_ mutatePerson: (inout EditVM) -> Void) {
        var person: EditVM = self.editVM
        let oldPerson = person
        
        mutatePerson(&person)
        
        let personDiff = oldPerson.diffed(with: person)
        personDidChange(diff: personDiff)
    }
    
    private func personDidChange(diff: EditVM.Diff) {
        guard diff.hasChanges else { return }
        
        editVM = diff.to
        effectCollectionView.reloadData()
        
        addUpdateTemplateObject(editModel: editVM)
        addUpdateShapesObject(editModel: editVM)
        updateTemplateForUndoRedo(editModel: editVM)
        updateShapesAssetForUndoAndRedo(editModel: editVM)
        setBackgroundForUndoRedo(editModel: editVM)
        addUpdateEffectObject(editModel: editVM)
        updateContrastOfEffects(editModel: editVM)
        updateBrightnessOfEffects(editModel: editVM)
        updateSaturationOfEffects(editModel: editVM)
        render(editModel: editVM)
        undoManager.registerUndo(withTarget: self) { target in
            target.modifyPerson { person in
                person = diff.from
            }
        }
        
        DispatchQueue.main.async {
            self.undoBtn.isEnabled = self.undoManager.canUndo
            self.redoBtn.isEnabled = self.undoManager.canRedo
        }
    }
    
    @IBAction func undoBtnAction(sender : UIButton){
        undoManager.undo()
    }
    
    @IBAction func redoBtnAction(sender : UIButton){
        undoManager.redo()
    }
    
}
