//
//  Login.swift
//  demo1

import UIKit
import SnapKit

class Login: UIViewController,UITextFieldDelegate {
  
  let titleLabel: UILabel = {
    let label = UILabel()
    label.text = "登录"
    label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
    return label
  }()
  
  let usernameTextField: UITextField = {
    let textField = UITextField()
    textField.placeholder = "用户名"
    textField.borderStyle = .roundedRect
    textField.autocapitalizationType = .none
    return textField
  }()
  
  let passwordTextField: UITextField = {
    let textField = UITextField()
    textField.placeholder = "密码"
    textField.isSecureTextEntry = true
    textField.borderStyle = .roundedRect
    textField.autocapitalizationType = .none
    return textField
  }()
  
  
  let loginButton: UIButton = {
    let button = UIButton()
    button.setTitle("登录", for: .normal)
    button.backgroundColor = .systemBlue
    button.setTitleColor(.white, for: .normal)
    button.layer.cornerRadius = 5
    return button
  }()
  
  let switchModeButton: UIButton = {
    let button = UIButton()
    button.setTitle("没有账号？点击注册", for: .normal)
    button.setTitleColor(.systemBlue, for: .normal)
    button.titleLabel?.font = UIFont.systemFont(ofSize: 14)
    return button
  }()
  
  var isRegisterMode = false
  
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .white
    usernameTextField.delegate = self
    passwordTextField.delegate = self
    let tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped))
    view.addGestureRecognizer(tapGesture)
    viewSetUp()
    frameSetup()
    bindEvent()
  }
  
  func viewSetUp(){
    view.addSubview(titleLabel)
    view.addSubview(usernameTextField)
    view.addSubview(passwordTextField)
    view.addSubview(loginButton)
    view.addSubview(switchModeButton)
  }
  
  func frameSetup() {
    titleLabel.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.top.equalTo(view.safeAreaLayoutGuide).offset(40)
    }
    usernameTextField.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.top.equalTo(titleLabel.snp.bottom).offset(100)
      make.leading.equalTo(view).offset(20)
      make.trailing.equalTo(view).offset(-20)
    }
    
    passwordTextField.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.top.equalTo(usernameTextField.snp.bottom).offset(20)
      make.leading.equalTo(view).offset(20)
      make.trailing.equalTo(view).offset(-20)
    }
    
    loginButton.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.top.equalTo(passwordTextField.snp_bottomMargin).offset(100)
      make.width.equalTo(200)
      make.height.equalTo(40)
    }
    
    switchModeButton.snp.makeConstraints { make in
      make.centerX.equalToSuperview()
      make.top.equalTo(loginButton.snp.bottom).offset(20)
    }
  }
  
  func bindEvent(){
    loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
    switchModeButton.addTarget(self, action: #selector(switchMode), for: .touchUpInside)
  }
  
  @objc func switchMode() {
    isRegisterMode.toggle()
    if isRegisterMode {
      titleLabel.text = "注册"
      loginButton.setTitle("注册", for: .normal)
      switchModeButton.setTitle("已有账号？点击登录", for: .normal)
    } else {
      titleLabel.text = "登录"
      loginButton.setTitle("登录", for: .normal)
      switchModeButton.setTitle("没有账号？点击注册", for: .normal)
    }
  }
  
  func textFieldDidBeginEditing(_ textField: UITextField) {
    if textField == usernameTextField {
      usernameTextField.becomeFirstResponder()
    }else{
      passwordTextField.becomeFirstResponder()
    }
  }
  
  @objc func viewTapped(_ textField: UITextField) {
    usernameTextField.resignFirstResponder()
    passwordTextField.resignFirstResponder()
  }
  
  @objc func loginButtonTapped() {

    if let account = usernameTextField.text,!account.isEmpty,
       let password = passwordTextField.text,!password.isEmpty{
      let parameters: [String: Any] = [
          "account": account,
          "password": password
      ]
      
      guard let jsonData = try? JSONSerialization.data(withJSONObject: parameters,options: []) else {
          print("Failed to convert parameters to JSON data")
          return
      }
      
      if isRegisterMode {
        handleRegister(body: jsonData)
      } else {
        handleLogin(body: jsonData)
      }
    }
  }
  
  func handleLogin(body: Data) {
    NetWorkManager.shared.toLogin(body: body) { result in
      switch result {
        case .success(let res):
          if res.code == 0 {
            LoginStatus.setlogin(true)
            LoginStatus.setExpiration(3600 * 24)
            UserInfo.shared.account = res.data.user.account
            UserInfo.shared.userId = res.data.user.userId
            DispatchQueue.main.async {
              let mainVC = Main()
              self.navigationController?.pushViewController(mainVC, animated: true)
            }
          }else{
            self.showAlert(message: res.message)
          }
        case .failure(let error):
          print("Login failed with error: \(error)")
      }
    }
  }
  
  func handleRegister(body: Data) {
    NetWorkManager.shared.toRegister(body: body) { result in
      switch result {
        case .success(let res):
          if res.code == 0 {
            LoginStatus.setlogin(true)
            LoginStatus.setExpiration(3600 * 24)
            UserInfo.shared.account = res.data.user.account
            UserInfo.shared.userId = res.data.user.userId
            DispatchQueue.main.async {
              let mainVC = Main()
              self.navigationController?.pushViewController(mainVC, animated: true)
            }
          }else{
            self.showAlert(message: res.message)
          }
        case .failure(let error):
          print("Register failed with error: \(error)")
      }
    }
  }
  
  func showAlert(message: String) {
    let alert = UIAlertController(title: "提示", message: message, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "确定", style: .default, handler: nil))
    present(alert, animated: true, completion: nil)
  }
}
