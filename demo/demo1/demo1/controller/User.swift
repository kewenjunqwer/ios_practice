//
//  User.swift
//  demo1
//
//  Created by wps on 2023/12/7.
//

import UIKit
import SnapKit

class User: UIViewController {

    let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .systemGray4
        imageView.layer.cornerRadius = 40
        imageView.layer.masksToBounds = true
        imageView.contentMode = .center
        if let image = UIImage(systemName: "person.fill") {
            imageView.image = image
            imageView.tintColor = .white
        }
        return imageView
    }()
    
    let accountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        label.textAlignment = .center
        return label
    }()
    
    let logoutButton: UIButton = {
        let button = UIButton()
        button.setTitle("退出登录", for: .normal)
        button.backgroundColor = .systemRed
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        return button
    }()
    
    let loginPromptLabel: UILabel = {
        let label = UILabel()
        label.text = "您还未登录"
        label.font = UIFont.systemFont(ofSize: 18)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    let goLoginButton: UIButton = {
        let button = UIButton()
        button.setTitle("去登录", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        return button
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupViews()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUI()
    }
    
    func setupViews() {
        view.addSubview(avatarImageView)
        view.addSubview(accountLabel)
        view.addSubview(logoutButton)
        view.addSubview(loginPromptLabel)
        view.addSubview(goLoginButton)
        
        avatarImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(60)
            make.width.height.equalTo(80)
        }
        
        accountLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(20)
            make.leading.equalTo(view).offset(20)
            make.trailing.equalTo(view).offset(-20)
        }
        
        logoutButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(accountLabel.snp.bottom).offset(40)
            make.width.equalTo(200)
            make.height.equalTo(44)
        }
        
        loginPromptLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(avatarImageView.snp.bottom).offset(20)
        }
        
        goLoginButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(loginPromptLabel.snp.bottom).offset(20)
            make.width.equalTo(200)
            make.height.equalTo(44)
        }
        
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        goLoginButton.addTarget(self, action: #selector(goLoginTapped), for: .touchUpInside)
    }
    
    func updateUI() {
        if LoginStatus.islogin() && !LoginStatus.hasExpired() {
            accountLabel.text = UserInfo.shared.account ?? "未知用户"
            avatarImageView.isHidden = false
            accountLabel.isHidden = false
            logoutButton.isHidden = false
            loginPromptLabel.isHidden = true
            goLoginButton.isHidden = true
        } else {
            avatarImageView.isHidden = true
            accountLabel.isHidden = true
            logoutButton.isHidden = true
            loginPromptLabel.isHidden = false
            goLoginButton.isHidden = false
        }
    }
    
    @objc func logoutTapped() {
        let alert = UIAlertController(title: "退出登录", message: "确定要退出登录吗？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .destructive) { _ in
            LoginStatus.logout()
            UserInfo.shared.account = nil
            UserInfo.shared.userId = nil
            // 返回登录页
            if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.switchToLogin()
            }
        })
        present(alert, animated: true)
    }
    
    @objc func goLoginTapped() {
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            sceneDelegate.switchToLogin()
        }
    }
}
