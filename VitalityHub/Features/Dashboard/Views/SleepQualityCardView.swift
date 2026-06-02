//
//  SleepQualityCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class SleepQualityCardView: UIView {
    
    let titleLabel = UILabel()
    let actionButton = UIButton(type: .system)
    let circularProgress = CircularProgressView()
    let progressLabel = UILabel()
    let subtitleLabel = UILabel()
    let chartView = UIView()
    
    private let gradientLayer = CAGradientLayer()
    
    // Chart specific
    private let chartLineLayer = CAShapeLayer()
    private let chartGradientLayer = CAGradientLayer()
    private let chartGradientMask = CAShapeLayer()
    private let highlightLine = UIView()
    private let highlightDot = UIView()
    private let tooltipView = UIView()
    private let tooltipTitle = UILabel()
    private let tooltipValue = UILabel()
    
    private var currentHours: Float = -1
    private var currentWeeklyData: [Double] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        chartGradientLayer.frame = chartView.bounds
    }
    
    private func setup() {
        gradientLayer.colors = [
            UIColor(red: 0.28, green: 0.18, blue: 0.45, alpha: 1.0).cgColor,
            UIColor(red: 0.18, green: 0.10, blue: 0.35, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.cornerRadius = 24
        layer.insertSublayer(gradientLayer, at: 0)
        
        layer.cornerRadius = 24
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.05).cgColor
        
        // Title
        titleLabel.text = "Sleep Quality"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Action Button
        actionButton.setImage(UIImage(systemName: "moon"), for: .normal)
        actionButton.tintColor = .white
        actionButton.backgroundColor = UIColor(red: 0.45, green: 0.30, blue: 1.0, alpha: 1.0)
        actionButton.layer.cornerRadius = 20
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(actionButton)
        
        // Progress Ring
        circularProgress.trackColor = UIColor.white.withAlphaComponent(0.05)
        circularProgress.gradientColors = [
            UIColor(red: 0.6, green: 0.4, blue: 1.0, alpha: 1.0),
            UIColor(red: 0.3, green: 0.5, blue: 1.0, alpha: 1.0)
        ]
        circularProgress.translatesAutoresizingMaskIntoConstraints = false
        addSubview(circularProgress)
        
        // Add glow to the ring
        circularProgress.layer.shadowColor = UIColor(red: 0.5, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
        circularProgress.layer.shadowRadius = 25
        circularProgress.layer.shadowOpacity = 0.5
        circularProgress.layer.shadowOffset = .zero
        
        // Text inside ring
        let moonIcon = UIImageView(image: UIImage(systemName: "moon.fill"))
        moonIcon.tintColor = .systemYellow
        moonIcon.translatesAutoresizingMaskIntoConstraints = false
        addSubview(moonIcon)
        
        progressLabel.textAlignment = .center
        progressLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressLabel)
        
        subtitleLabel.text = "hours tonight"
        subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(subtitleLabel)
        
        // Chart View
        chartView.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        chartView.layer.cornerRadius = 20
        chartView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(chartView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            actionButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            actionButton.widthAnchor.constraint(equalToConstant: 40),
            actionButton.heightAnchor.constraint(equalToConstant: 40),
            
            circularProgress.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 45),
            circularProgress.centerXAnchor.constraint(equalTo: centerXAnchor),
            circularProgress.widthAnchor.constraint(equalToConstant: 180),
            circularProgress.heightAnchor.constraint(equalToConstant: 180),
            
            progressLabel.centerYAnchor.constraint(equalTo: circularProgress.centerYAnchor, constant: 8),
            progressLabel.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            
            moonIcon.bottomAnchor.constraint(equalTo: progressLabel.topAnchor, constant: -6),
            moonIcon.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            moonIcon.widthAnchor.constraint(equalToConstant: 26),
            moonIcon.heightAnchor.constraint(equalToConstant: 26),
            
            subtitleLabel.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 2),
            subtitleLabel.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            
            chartView.topAnchor.constraint(equalTo: circularProgress.bottomAnchor, constant: 45),
            chartView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            chartView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            chartView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            chartView.heightAnchor.constraint(equalToConstant: 180)
        ])
        
        addFloatingStars()
    }
    
    private func addFloatingStars() {
        let star1 = UIImageView(image: UIImage(systemName: "star.fill"))
        star1.tintColor = .systemYellow
        star1.translatesAutoresizingMaskIntoConstraints = false
        addSubview(star1)
        
        let star2 = UIImageView(image: UIImage(systemName: "star.fill"))
        star2.tintColor = .systemYellow
        star2.translatesAutoresizingMaskIntoConstraints = false
        addSubview(star2)
        
        let star3 = UIImageView(image: UIImage(systemName: "star.fill"))
        star3.tintColor = .systemYellow
        star3.translatesAutoresizingMaskIntoConstraints = false
        addSubview(star3)
        
        NSLayoutConstraint.activate([
            star1.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor, constant: -40),
            star1.bottomAnchor.constraint(equalTo: circularProgress.topAnchor, constant: 10),
            star1.widthAnchor.constraint(equalToConstant: 8),
            star1.heightAnchor.constraint(equalToConstant: 8),
            
            star2.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            star2.bottomAnchor.constraint(equalTo: circularProgress.topAnchor, constant: -15),
            star2.widthAnchor.constraint(equalToConstant: 16),
            star2.heightAnchor.constraint(equalToConstant: 16),
            
            star3.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor, constant: 35),
            star3.bottomAnchor.constraint(equalTo: circularProgress.topAnchor, constant: 5),
            star3.widthAnchor.constraint(equalToConstant: 12),
            star3.heightAnchor.constraint(equalToConstant: 12)
        ])
        
        let stars = [star1, star2, star3]
        for (index, star) in stars.enumerated() {
            UIView.animate(withDuration: 1.5, delay: Double(index) * 0.3, options: [.autoreverse, .repeat, .curveEaseInOut], animations: {
                star.alpha = 0.3
                star.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            }, completion: nil)
            
            let floatAnim = CABasicAnimation(keyPath: "transform.translation.y")
            floatAnim.duration = 2.0 + Double(index) * 0.5
            floatAnim.fromValue = 0
            floatAnim.toValue = -8
            floatAnim.autoreverses = true
            floatAnim.repeatCount = .infinity
            floatAnim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            floatAnim.timeOffset = Double(index) * 0.5
            star.layer.add(floatAnim, forKey: "floating")
        }
    }
    
    func configure(hours: Float, target: Float, weeklyData: [Double] = [6.0, 7.0, 5.5, 8.1, 7.5, 6.5, 7.0]) {
        if hours == currentHours && weeklyData == currentWeeklyData {
            return
        }
        currentHours = hours
        currentWeeklyData = weeklyData
        
        let displayHours = String(format: "%.1f", hours)
        
        let attrString = NSMutableAttributedString(string: "\(displayHours)", attributes: [
            .font: UIFont.systemFont(ofSize: 42, weight: .bold),
            .foregroundColor: UIColor.white
        ])
        attrString.append(NSAttributedString(string: " h", attributes: [
            .font: UIFont.systemFont(ofSize: 22, weight: .bold),
            .foregroundColor: UIColor.white
        ]))
        
        progressLabel.attributedText = attrString
        circularProgress.setProgressWithAnimation(duration: 1.0, value: hours / target)
        
        drawLineChart(with: weeklyData)
    }
    
    private func drawLineChart(with data: [Double]) {
        chartView.subviews.forEach { $0.removeFromSuperview() }
        chartView.layer.sublayers?.forEach {
            if $0 is CAShapeLayer || $0 is CAGradientLayer { $0.removeFromSuperlayer() }
        }
        
        let chartWidth = UIScreen.main.bounds.width - 80
        let chartHeight: CGFloat = 100
        let topOffset: CGFloat = 30
        let leftOffset: CGFloat = 40
        
        // Draw Y axis labels
        let yLabels = [10, 6, 3, 0]
        for yVal in yLabels {
            let label = UILabel()
            label.text = "\(yVal)"
            label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            label.textColor = UIColor.white.withAlphaComponent(0.6)
            label.translatesAutoresizingMaskIntoConstraints = false
            chartView.addSubview(label)
            
            let yPos = topOffset + chartHeight - (CGFloat(yVal) / 10.0 * chartHeight)
            NSLayoutConstraint.activate([
                label.trailingAnchor.constraint(equalTo: chartView.leadingAnchor, constant: leftOffset - 12),
                label.centerYAnchor.constraint(equalTo: chartView.topAnchor, constant: yPos)
            ])
        }
        
        // Draw X axis line
        let xLine = UIView()
        xLine.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        xLine.translatesAutoresizingMaskIntoConstraints = false
        chartView.addSubview(xLine)
        NSLayoutConstraint.activate([
            xLine.leadingAnchor.constraint(equalTo: chartView.leadingAnchor, constant: leftOffset),
            xLine.trailingAnchor.constraint(equalTo: chartView.trailingAnchor, constant: -20),
            xLine.topAnchor.constraint(equalTo: chartView.topAnchor, constant: topOffset + chartHeight),
            xLine.heightAnchor.constraint(equalToConstant: 1)
        ])
        
        var days: [String] = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE"
        
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // Monday
        let today = Date()
        
        if let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) {
            for i in 0..<7 {
                if let date = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                    days.append(dateFormatter.string(from: date))
                }
            }
        }
        
        let graphWidth = chartWidth - leftOffset - 20
        let stepX = graphWidth / CGFloat(max(1, days.count - 1))
        
        var points: [CGPoint] = []
        
        for (i, day) in days.enumerated() {
            let label = UILabel()
            label.text = day
            label.font = UIFont.systemFont(ofSize: 11, weight: .medium)
            label.textColor = UIColor.white.withAlphaComponent(0.6)
            label.translatesAutoresizingMaskIntoConstraints = false
            chartView.addSubview(label)
            
            let xPos = leftOffset + CGFloat(i) * stepX
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: chartView.leadingAnchor, constant: xPos),
                label.topAnchor.constraint(equalTo: xLine.bottomAnchor, constant: 8)
            ])
            
            let val = min(10.0, max(0.0, data.indices.contains(i) ? data[i] : 0.0))
            let yPos = topOffset + chartHeight - (CGFloat(val) / 10.0 * chartHeight)
            points.append(CGPoint(x: xPos, y: yPos))
        }
        
        // Build smooth bezier path
        let path = UIBezierPath()
        if let first = points.first {
            path.move(to: first)
            for i in 1..<points.count {
                let prev = points[i - 1]
                let current = points[i]
                let cpDistance = (current.x - prev.x) * 0.5
                let cp1 = CGPoint(x: prev.x + cpDistance, y: prev.y)
                let cp2 = CGPoint(x: current.x - cpDistance, y: current.y)
                path.addCurve(to: current, controlPoint1: cp1, controlPoint2: cp2)
            }
        }
        
        // Gradient fill
        let fillPath = UIBezierPath(cgPath: path.cgPath)
        fillPath.addLine(to: CGPoint(x: points.last?.x ?? 0, y: topOffset + chartHeight))
        fillPath.addLine(to: CGPoint(x: points.first?.x ?? 0, y: topOffset + chartHeight))
        fillPath.close()
        
        chartGradientMask.path = fillPath.cgPath
        
        chartGradientLayer.colors = [
            UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 0.4).cgColor,
            UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 0.0).cgColor
        ]
        chartGradientLayer.locations = [0.0, 1.0]
        chartGradientLayer.mask = chartGradientMask
        chartView.layer.addSublayer(chartGradientLayer)
        
        // Line stroke
        chartLineLayer.path = path.cgPath
        chartLineLayer.strokeColor = UIColor(red: 0.75, green: 0.45, blue: 1.0, alpha: 1.0).cgColor
        chartLineLayer.lineWidth = 3
        chartLineLayer.fillColor = UIColor.clear.cgColor
        chartLineLayer.lineCap = .round
        chartLineLayer.lineJoin = .round
        chartView.layer.addSublayer(chartLineLayer)
        
            let todayString = dateFormatter.string(from: today)
            let highlightIndex = days.firstIndex(of: todayString) ?? (points.count - 1)
        if points.indices.contains(highlightIndex) {
            let pt = points[highlightIndex]
            
            highlightLine.backgroundColor = UIColor.white.withAlphaComponent(0.6)
            highlightLine.translatesAutoresizingMaskIntoConstraints = false
            chartView.addSubview(highlightLine)
            
            NSLayoutConstraint.activate([
                highlightLine.centerXAnchor.constraint(equalTo: chartView.leadingAnchor, constant: pt.x),
                highlightLine.topAnchor.constraint(equalTo: chartView.topAnchor, constant: pt.y),
                highlightLine.bottomAnchor.constraint(equalTo: xLine.topAnchor)
            ])
            
            highlightDot.backgroundColor = .white
            highlightDot.layer.cornerRadius = 4.5
            highlightDot.layer.borderWidth = 2.5
            highlightDot.layer.borderColor = UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
            highlightDot.translatesAutoresizingMaskIntoConstraints = false
            chartView.addSubview(highlightDot)
            
            NSLayoutConstraint.activate([
                highlightDot.centerXAnchor.constraint(equalTo: chartView.leadingAnchor, constant: pt.x),
                highlightDot.centerYAnchor.constraint(equalTo: chartView.topAnchor, constant: pt.y),
                highlightDot.widthAnchor.constraint(equalToConstant: 9),
                highlightDot.heightAnchor.constraint(equalToConstant: 9)
            ])
            
            // Tooltip
            tooltipView.backgroundColor = UIColor(red: 0.08, green: 0.05, blue: 0.12, alpha: 1.0)
            tooltipView.layer.cornerRadius = 14
            tooltipView.translatesAutoresizingMaskIntoConstraints = false
            chartView.addSubview(tooltipView)
            
            tooltipTitle.text = days[highlightIndex]
            tooltipTitle.font = UIFont.systemFont(ofSize: 15, weight: .bold)
            tooltipTitle.textColor = .white
            tooltipTitle.translatesAutoresizingMaskIntoConstraints = false
            tooltipView.addSubview(tooltipTitle)
            
            tooltipValue.text = "hours : \(String(format: "%.1f", data[highlightIndex]))"
            tooltipValue.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            tooltipValue.textColor = UIColor(red: 0.75, green: 0.45, blue: 1.0, alpha: 1.0)
            tooltipValue.translatesAutoresizingMaskIntoConstraints = false
            tooltipView.addSubview(tooltipValue)
            
            if highlightIndex == points.count - 1 {
                // Last point, anchor tooltip to the left of the highlight line
                tooltipView.trailingAnchor.constraint(equalTo: highlightLine.leadingAnchor, constant: -8).isActive = true
            } else {
                // Otherwise anchor it to the right
                tooltipView.leadingAnchor.constraint(equalTo: highlightLine.trailingAnchor, constant: 8).isActive = true
            }
            
            NSLayoutConstraint.activate([
                tooltipView.centerYAnchor.constraint(equalTo: chartView.topAnchor, constant: pt.y + 15),
                tooltipView.widthAnchor.constraint(equalToConstant: 95),
                tooltipView.heightAnchor.constraint(equalToConstant: 65),
                
                tooltipTitle.leadingAnchor.constraint(equalTo: tooltipView.leadingAnchor, constant: 14),
                tooltipTitle.topAnchor.constraint(equalTo: tooltipView.topAnchor, constant: 12),
                
                tooltipValue.leadingAnchor.constraint(equalTo: tooltipView.leadingAnchor, constant: 14),
                tooltipValue.topAnchor.constraint(equalTo: tooltipTitle.bottomAnchor, constant: 4)
            ])
            
            // Add shadow to tooltip
            tooltipView.layer.shadowColor = UIColor.black.cgColor
            tooltipView.layer.shadowOpacity = 0.4
            tooltipView.layer.shadowOffset = CGSize(width: 0, height: 4)
            tooltipView.layer.shadowRadius = 8
        }
        
        // Animate line drawing
        let anim = CABasicAnimation(keyPath: "strokeEnd")
        anim.fromValue = 0
        anim.toValue = 1
        anim.duration = 1.2
        anim.timingFunction = CAMediaTimingFunction(name: .easeOut)
        chartLineLayer.add(anim, forKey: "draw")
        
        let fadeAnim = CABasicAnimation(keyPath: "opacity")
        fadeAnim.fromValue = 0
        fadeAnim.toValue = 1
        fadeAnim.duration = 1.2
        chartGradientLayer.add(fadeAnim, forKey: "fade")
    }
}
