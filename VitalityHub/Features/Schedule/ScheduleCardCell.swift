//
//  ScheduleCardCell.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class ScheduleCardCell: UITableViewCell {
    
    static let identifier = "ScheduleCardCell"
    
    private let container = UIView()
    private let iconView = UIImageView()
    private let timeLabel = UILabel()
    private let titleLabel = UILabel()
    private let doseLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    private func setup() {
        backgroundColor = .clear
        selectionStyle = .none
        
        container.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(container)
        
        iconView.contentMode = .center
        iconView.layer.cornerRadius = 20
        iconView.clipsToBounds = true
        iconView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(iconView)
        
        timeLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        timeLabel.textColor = .lightText
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(timeLabel)
        
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(titleLabel)
        
        doseLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        doseLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        doseLabel.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(doseLabel)
        
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            container.heightAnchor.constraint(equalToConstant: 80),
            
            iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40),
            
            timeLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 16),
            timeLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 2),
            
            doseLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            doseLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2)
        ])
    }
    
    func configure(time: String, title: String, isTaken: Bool, doseText: String? = nil) {
        timeLabel.text = time
        titleLabel.text = title
        doseLabel.text = doseText
        
        iconView.image = UIImage(systemName: isTaken ? "checkmark.circle.fill" : "pills.fill")
        iconView.tintColor = .white
        iconView.backgroundColor = isTaken ? .systemGreen : .systemOrange
        
        if isTaken {
            let attr = NSMutableAttributedString(string: title)
            attr.addAttribute(.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attr.length))
            attr.addAttribute(.foregroundColor, value: UIColor.lightText, range: NSRange(location: 0, length: attr.length))
            titleLabel.attributedText = attr
            container.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        } else {
            titleLabel.attributedText = NSAttributedString(string: title)
            titleLabel.textColor = .white
            container.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        }
    }
}
