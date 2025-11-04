//
//  TPTextField.swift
//  Typerium
//
//  Created by Mohit Kumar on 20/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import JVFloatLabeledTextField

enum TextFieldTypeInfo {
    case DEFAULT
    case EMAIL_ID
    case SECURE_TEXT
}

@objc protocol TPTextFieldDelegate {
    @objc optional func tpTextFieldShouldBeginEditing(_ textField: UITextField) -> Bool
    @objc optional func tpTextFieldDidEndEditing(_ textField: UITextField)
    @objc optional func tpTextField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
    @objc optional func tpTextFieldDidBeginEditing(_ textField: UITextField)
    @objc optional func tpTextFieldShouldEndEditing(_ textField: UITextField) -> Bool
    @objc optional func tpTextFieldShouldClear(_ textField: UITextField) -> Bool
    @objc optional func tpTextFieldShouldReturn(_ textField: UITextField) -> Bool
    @objc optional func tpTextDidChange(_ textField: UITextField)
}
/*
 NOTE: To make all the properties of this class work please set default size of the view to 60 pixel.
 */
class TPTextField: UIView {

    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    let gradientViewVerticalMargin: CGFloat = CGFloat(1.0)
    var tpTextFieldDelegate: TPTextFieldDelegate? = nil
    var textfieldType: TextFieldTypeInfo!
    
    lazy var gradientView: TPGradientView = {
        let verticalMargin: CGFloat = gradientViewVerticalMargin
        let height = self.frame.height - (2 * verticalMargin)
        let view = TPGradientView(frame: CGRect(x: 0.0, y: verticalMargin, width: (UIScreen.main.bounds.size.width - 60) , height: height))
        view.isHidden = false
        view.backgroundColor = UIColor(named: "gray")
        return view
    }()
    
    lazy var textfield: JVFloatLabeledTextField = {
        let jvTextField = JVFloatLabeledTextField()
        let verticalMargin: CGFloat = CGFloat(2.0)
        let horizontalMargin: CGFloat = CGFloat(1.0)
        let height = self.frame.height - (2 * verticalMargin)
        let width = (UIScreen.main.bounds.size.width - 60) - (horizontalMargin*2) //No width from back of the textfield
        jvTextField.frame = CGRect(x: horizontalMargin, y: verticalMargin, width: width, height: height)
        setTextfield(jvTextField)
        return jvTextField
    }()
    
    lazy var actionBtn: UIButton = {
        let height = self.frame.height - (2 * gradientViewVerticalMargin)
        let width = height
        let xInfo = (UIScreen.main.bounds.size.width - 60) - 2.0
        let btn = UIButton(type: .custom)
        btn.frame = CGRect(x: xInfo, y: gradientViewVerticalMargin, width: 0, height: height)
        return btn
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    convenience init() {
        self.init(frame: CGRect.zero)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupView()
    }

   private func setupView() {
        self.setViewProp()
        self.addSubViews()
        self.setupActions()
    }
    
    private func setViewProp() {
        translatesAutoresizingMaskIntoConstraints = false
        self.layer.cornerRadius = 8.0
        self.clipsToBounds = false
        self.backgroundColor = .clear
    }

    private func addSubViews() {
        self.addSubview(gradientView)
        self.addSubview(textfield)
        self.addSubview(actionBtn)
    }
    
    private func setupActions() {
        actionBtn.addTarget(self, action: #selector(actionBtnPressed(_ :)), for: .touchUpInside)
    }
    
    @objc private func actionBtnPressed(_ sender: UIButton) {
        if self.textfieldType == TextFieldTypeInfo.SECURE_TEXT {
            actionBtn.isSelected = !actionBtn.isSelected
            textfield.isSecureTextEntry = !actionBtn.isSelected
        }
    }
    
    private func setTextfield(_ tf: JVFloatLabeledTextField) {
        tf.layer.cornerRadius = 8.0
        tf.clipsToBounds = false
        
        tf.delegate = self
        tf.removeTarget(nil, action: nil, for: .allEvents)
        tf.addTarget(self, action: #selector(textDidChange(_ :)), for: .editingChanged)
        
        tf.floatingLabel.font = UIFont.regularFontOfSize(11.0) //UIFont.systemFont(ofSize: 11.0)
        tf.floatingLabel.backgroundColor =  UIColor(named: "blackClr")!
        
        tf.setLeftPaddingPoints(16.0)
        tf.floatingLabelXPadding = 0.0
        tf.floatingLabelYPadding = -8.0
        
//        tf.keepBaseline = true
        tf.font = UIFont.regularFontOfSize(15.0) //UIFont.systemFont(ofSize: 15.0)
        tf.tintColor = .white //UIColor(named: "BlueBackClr")!
        tf.textColor = .white
        tf.backgroundColor = UIColor(named: "textFieldBackClr")!
    }
}

extension TPTextField {
    //functions called from outside
    public func setTextfield(placeholderText: String, floatingLabel: String, textfieldType tfType: TextFieldTypeInfo = TextFieldTypeInfo.DEFAULT, normalImageStr: String? = nil, selectedImageStr: String? = nil) {
        textfield.attributedPlaceholder = NSAttributedString(string: placeholderText,
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray])
        
        textfield.floatingLabel.text = floatingLabel
        
        self.textfieldType = tfType
        if self.textfieldType == TextFieldTypeInfo.SECURE_TEXT {
            textfield.isSecureTextEntry = true
            actionBtn.tintColor = UIColor(named: "textClr")!
        }
        else if self.textfieldType == TextFieldTypeInfo.EMAIL_ID {
            textfield.keyboardType = .emailAddress
            textfield.autocorrectionType = .no
        }
        
        
        if normalImageStr != nil {
            self.actionBtn.setImage(UIImage(named: normalImageStr!), for: .normal)
            self.actionBtn.setImage(UIImage(named: normalImageStr!), for: .highlighted)
            self.actionBtn.setImage(UIImage(named: normalImageStr!), for: .selected)
        }
        
        if selectedImageStr != nil {
            self.actionBtn.setImage(UIImage(named: selectedImageStr!), for: .selected)
        }
        
        self.actionBtn.setImage(UIImage(named: "cross"), for: .disabled)
    }
    
    public func setErrorState() {
        showActionBtn(forTextField: textfield)
        actionBtn.isEnabled = false
    }
}

extension TPTextField: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        textField.textColor = .white
        
        actionBtn.isEnabled = true
        if self.textfieldType == TextFieldTypeInfo.EMAIL_ID {
            hideActionBtn(forTextField: textField)
            actionBtn.isSelected = false
        }
        
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return true
        }
        
        guard let _ = textfieldDelegate.tpTextFieldShouldBeginEditing else {
            return true
        }
        
        return textfieldDelegate.tpTextFieldShouldBeginEditing!(textfield)
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return
        }
        
        textfieldDelegate.tpTextFieldDidEndEditing?(textfield)
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        let text = textField.text ?? ""
        if self.textfieldType == TextFieldTypeInfo.EMAIL_ID {
            if text.isValidEmail(){
                self.showActionBtn(forTextField: textField)
            }
            else {
                self.hideActionBtn(forTextField: textField)
            }
        }
        
        
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return true
        }
        
        guard let _ = textfieldDelegate.tpTextFieldShouldEndEditing else {
            return true
        }
        
        return textfieldDelegate.tpTextFieldShouldEndEditing!(textField)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.textColor = UIColor(named: "textClr")!
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return
        }
        
        textfieldDelegate.tpTextFieldDidEndEditing?(textField)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return true
        }
        
        guard let _ = textfieldDelegate.tpTextField else {
            return true
        }
        
        
        return textfieldDelegate.tpTextField!(textfield, shouldChangeCharactersIn: range, replacementString: string)
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return true
        }
        
        guard let _ = textfieldDelegate.tpTextFieldShouldClear else {
            return true
        }
        
        return textfieldDelegate.tpTextFieldShouldClear!(textField)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return true
        }
        
        guard let _ = textfieldDelegate.tpTextFieldShouldReturn else {
            return true
        }
        
        return textfieldDelegate.tpTextFieldShouldReturn!(textField)
    }
    
    @objc func textDidChange(_ textField: UITextField) {
        guard let completeString = textField.text else {
            return
        }
        
        if completeString.count > 0 {
            textfield.placeholderYPadding = -16
            gradientView.isHidden = false
            gradientView.backgroundColor = UIColor(named: "BlueBackClr")
        }
        else {
            textfield.placeholderYPadding = 0
            gradientView.isHidden = false
            gradientView.backgroundColor = UIColor(named: "gray")
        }
        
        if self.textfieldType == TextFieldTypeInfo.SECURE_TEXT {
            if completeString.count > 0 {
                self.showActionBtn(forTextField: textField)
            }
            else {
                self.hideActionBtn(forTextField: textField)
            }
        }
        
        guard let textfieldDelegate = tpTextFieldDelegate else {
            return
        }
        
        textfieldDelegate.tpTextDidChange!(textField)
    }
    
    private func showActionBtn(forTextField tf: UITextField) {
        actionBtn.frame = CGRect(x: actionBtn.frame.maxX - 40.0, y: actionBtn.frame.minY, width: 40.0, height: actionBtn.frame.height)
        tf.setRightPaddingPoints(40.0)
    }
    
    private func hideActionBtn(forTextField tf: UITextField) {
        actionBtn.frame = CGRect(x: actionBtn.frame.maxX, y: actionBtn.frame.minY, width: 0.0, height: actionBtn.frame.height)
        tf.setRightPaddingPoints(0.0)
    }
}
