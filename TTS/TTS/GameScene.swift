//
//  GameScene.swift
//  TTS
//
//  Created by ZhangShengYuan on 2025/9/24.
//

import SpriteKit

class GameScene: SKScene {

    // 游戏板设置
    let boardWidth = 10
    let boardHeight = 20
    let blockSize: CGFloat = 30.0

    // 游戏状态
    var gameBoard = [[Int]]()
    var currentPiece: TetrisPiece?
    var nextPiece: TetrisPiece?
    var currentPiecePosition = CGPoint(x: 4, y: 0)
    var score = 0
    var level = 1
    var linesCleared = 0
    var gameRunning = false
    var dropTimer: Timer?

    // 赛伯朋克计分系统
    var lives = 3
    var comboMultiplier = 1
    var lastClearWasCombo = false
    var wasQuickDrop = false

    // UI 元素
    var scoreLabel: SKLabelNode!
    var levelLabel: SKLabelNode!
    var linesLabel: SKLabelNode!
    var nextPieceLabel: SKLabelNode!
    var gameOverLabel: SKLabelNode!
    var livesLabel: SKLabelNode!
    var comboLabel: SKLabelNode!
    var boardNode: SKNode!
    var nextPiecePreview: SKNode!

    // 控制按钮
    var leftButton: SKSpriteNode!
    var rightButton: SKSpriteNode!
    var upButton: SKSpriteNode!
    var downButton: SKSpriteNode!

    // 赛伯朋克方块颜色 (霓虹色调)
    let pieceColors: [SKColor] = [
        SKColor(red: 0.0, green: 1.0, blue: 1.0, alpha: 1.0),     // I - 青色霓虹
        SKColor(red: 1.0, green: 1.0, blue: 0.0, alpha: 1.0),     // O - 黄色霓虹
        SKColor(red: 0.8, green: 0.0, blue: 1.0, alpha: 1.0),     // T - 紫色霓虹
        SKColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0),     // S - 绿色霓虹
        SKColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0),     // Z - 红色霓虹
        SKColor(red: 0.0, green: 0.4, blue: 1.0, alpha: 1.0),     // J - 蓝色霓虹
        SKColor(red: 1.0, green: 0.5, blue: 0.0, alpha: 1.0)      // L - 橙色霓虹
    ]

    // 赛伯朋克UI颜色
    let neonPink = SKColor(red: 1.0, green: 0.0, blue: 0.5, alpha: 1.0)
    let neonBlue = SKColor(red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0)
    let neonPurple = SKColor(red: 0.6, green: 0.0, blue: 1.0, alpha: 1.0)
    let neonGreen = SKColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
    
    override func didMove(to view: SKView) {
        // 显示启动动画
        showStartupAnimation()
    }

    func showStartupAnimation() {
        // 创建启动时的全息投影效果
        let startupLabel = SKLabelNode(fontNamed: "Courier-Bold")
        startupLabel.text = "NEON MATRIX\nINITIALIZING..."
        startupLabel.fontSize = 28
        startupLabel.fontColor = neonGreen
        startupLabel.position = CGPoint(x: size.width/2, y: size.height/2)
        startupLabel.numberOfLines = 2
        startupLabel.horizontalAlignmentMode = .center
        startupLabel.zPosition = 100
        addChild(startupLabel)

        // 启动动画序列
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.5)
        let wait = SKAction.wait(forDuration: 1.0)
        let fadeOut = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()
        let startupSequence = SKAction.sequence([scaleUp, wait, fadeOut, remove])

        startupLabel.run(startupSequence) {
            // 启动动画完成后初始化游戏
            self.setupGame()
            self.setupUI()
            self.startNewGame()
        }

        // 添加启动时的粒子效果
        let startupEmitter = SKEmitterNode()
        startupEmitter.particleTexture = createMatrixParticleTexture()
        startupEmitter.particleBirthRate = 200
        startupEmitter.particleLifetime = 2.0
        startupEmitter.particlePositionRange = CGVector(dx: size.width, dy: size.height)
        startupEmitter.particleSpeed = 50
        startupEmitter.particleSpeedRange = 25
        startupEmitter.particleAlpha = 0.8
        startupEmitter.particleAlphaRange = 0.4
        startupEmitter.particleColor = neonBlue
        startupEmitter.particleColorBlendFactor = 1.0
        startupEmitter.position = CGPoint(x: size.width/2, y: size.height/2)
        startupEmitter.zPosition = 50
        addChild(startupEmitter)

        // 启动粒子效果也跟随启动动画消失
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            startupEmitter.removeFromParent()
        }
    }

    func setupGame() {
        // 初始化游戏板
        gameBoard = Array(repeating: Array(repeating: 0, count: boardWidth), count: boardHeight)

        // 创建多层赛伯朋克背景
        createCyberpunkBackground()

        // 添加矩阵雨效果
        addMatrixRain()

        // 添加背景装饰元素
        addBackgroundDecorations()

        // 创建游戏板节点
        boardNode = SKNode()
        boardNode.position = CGPoint(x: size.width/2 - CGFloat(boardWidth) * blockSize/2,
                                   y: size.height/2 - CGFloat(boardHeight) * blockSize/2)
        addChild(boardNode)

        // 绘制赛伯朋克风格游戏板边框
        let border = SKShapeNode(rectOf: CGSize(width: CGFloat(boardWidth) * blockSize,
                                               height: CGFloat(boardHeight) * blockSize))
        border.strokeColor = neonBlue
        border.lineWidth = 4
        border.glowWidth = 2
        border.position = CGPoint(x: CGFloat(boardWidth-1) * blockSize/2,
                                y: CGFloat(boardHeight-1) * blockSize/2)
        boardNode.addChild(border)

        // 添加游戏板发光效果
        addBoardGlowEffect()
    }

    func createCyberpunkBackground() {
        // 基础深蓝色背景
        let baseBackground = SKSpriteNode(color: SKColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1.0), size: size)
        baseBackground.position = CGPoint(x: size.width/2, y: size.height/2)
        baseBackground.zPosition = -10
        addChild(baseBackground)

        // 添加渐变效果 - 多层渐变营造深度
        let gradientNode1 = SKSpriteNode(color: SKColor(red: 0.1, green: 0.0, blue: 0.2, alpha: 0.4), size: size)
        gradientNode1.position = CGPoint(x: size.width/2, y: size.height/2)
        gradientNode1.zPosition = -9
        addChild(gradientNode1)

        let gradientNode2 = SKSpriteNode(color: SKColor(red: 0.0, green: 0.0, blue: 0.1, alpha: 0.2), size: size)
        gradientNode2.position = CGPoint(x: size.width/2, y: size.height/2)
        gradientNode2.zPosition = -8.5
        addChild(gradientNode2)

        // 添加城市轮廓
        addCitySilhouette()

        // 添加天空中的飞艇或无人机
        addFlyingElements()
    }

    func addCitySilhouette() {
        // 创建赛伯朋克城市轮廓
        let cityHeight: CGFloat = 100
        let cityY = size.height - cityHeight/2

        for i in 0..<8 {
            let buildingWidth = CGFloat.random(in: 30...80)
            let buildingHeight = cityHeight + CGFloat.random(in: -20...50)
            let building = SKShapeNode(rectOf: CGSize(width: buildingWidth, height: buildingHeight))

            // 建筑颜色随机
            let colors = [neonBlue, neonPurple, neonPink, neonGreen]
            building.fillColor = colors[i % colors.count].withAlphaComponent(0.6)
            building.strokeColor = colors[i % colors.count]
            building.lineWidth = 1

            building.position = CGPoint(x: CGFloat(i) * 80 + 40, y: cityY - buildingHeight/2)
            building.zPosition = -8
            addChild(building)

            // 添加建筑灯光效果
            if Int.random(in: 0...2) == 0 {
                let light = SKShapeNode(circleOfRadius: 3)
                light.fillColor = SKColor.white
                light.strokeColor = colors[i % colors.count]
                light.lineWidth = 1
                light.position = CGPoint(x: building.position.x, y: building.position.y + buildingHeight/2 - 10)
                light.zPosition = -7
                addChild(light)

                // 灯光闪烁动画
                let blink = SKAction.sequence([
                    SKAction.fadeAlpha(to: 0.3, duration: Double.random(in: 0.5...2.0)),
                    SKAction.fadeAlpha(to: 1.0, duration: Double.random(in: 0.5...2.0))
                ])
                light.run(SKAction.repeatForever(blink))
            }
        }
    }

    func addFlyingElements() {
        // 添加天空中的无人机或飞艇
        for _ in 0..<3 {
            let flyingObject = SKShapeNode(circleOfRadius: 3)
            flyingObject.fillColor = neonBlue.withAlphaComponent(0.8)
            flyingObject.strokeColor = neonPink
            flyingObject.lineWidth = 1
            flyingObject.glowWidth = 1

            // 随机位置在天空中
            let startX = CGFloat.random(in: -50...size.width + 50)
            let startY = size.height - CGFloat.random(in: 150...250)
            flyingObject.position = CGPoint(x: startX, y: startY)
            flyingObject.zPosition = -7
            addChild(flyingObject)

            // 创建飞行路径
            let endX = startX > size.width/2 ? startX - 200 : startX + 200
            let endY = startY + CGFloat.random(in: -50...50)
            let flightDuration = Double.random(in: 8...15)

            let moveAction = SKAction.move(to: CGPoint(x: endX, y: endY), duration: flightDuration)
            let resetAction = SKAction.run { [weak self] in
                guard let self = self else { return }
                flyingObject.position = CGPoint(x: startX > self.size.width/2 ? startX - 400 : startX + 400, y: startY)
            }
            let sequence = SKAction.sequence([moveAction, resetAction])
            flyingObject.run(SKAction.repeatForever(sequence))

            // 添加尾迹效果
            let trailEmitter = SKEmitterNode()
            trailEmitter.particleTexture = createMatrixParticleTexture()
            trailEmitter.particleBirthRate = 10
            trailEmitter.particleLifetime = 0.5
            trailEmitter.particleSpeed = 0
            trailEmitter.particleAlpha = 0.6
            trailEmitter.particleColor = neonBlue
            trailEmitter.particleColorBlendFactor = 1.0
            trailEmitter.position = flyingObject.position
            trailEmitter.targetNode = self
            addChild(trailEmitter)

            // 让尾迹跟随无人机
            let followAction = SKAction.run {
                trailEmitter.position = flyingObject.position
            }
            run(SKAction.repeatForever(SKAction.sequence([followAction, SKAction.wait(forDuration: 0.1)])))
        }
    }

    func addBackgroundDecorations() {
        // 添加电路板风格的装饰线条
        for _ in 0..<15 {
            let line = SKShapeNode(rectOf: CGSize(width: CGFloat.random(in: 50...200), height: 1))
            line.fillColor = neonBlue.withAlphaComponent(0.3)
            line.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                  y: CGFloat.random(in: 0...size.height))
            line.zPosition = -6
            addChild(line)

            // 线条流动效果
            let move = SKAction.moveBy(x: CGFloat.random(in: -50...50), y: 0, duration: Double.random(in: 2...5))
            let sequence = SKAction.sequence([move, move.reversed()])
            line.run(SKAction.repeatForever(sequence))
        }

        // 添加数据管道
        addDataPipes()

        // 添加全息投影效果
        addHolographicElements()
    }

    func addBoardGlowEffect() {
        // 为游戏板添加外围发光效果
        let glowEffect = SKShapeNode(rectOf: CGSize(width: CGFloat(boardWidth) * blockSize + 20,
                                                   height: CGFloat(boardHeight) * blockSize + 20))
        glowEffect.fillColor = .clear
        glowEffect.strokeColor = neonPurple.withAlphaComponent(0.5)
        glowEffect.lineWidth = 6
        glowEffect.glowWidth = 3
        glowEffect.position = CGPoint(x: CGFloat(boardWidth-1) * blockSize/2,
                                    y: CGFloat(boardHeight-1) * blockSize/2)
        glowEffect.zPosition = -1
        boardNode.addChild(glowEffect)

        // 发光动画
        let pulse = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.8, duration: 1.0),
            SKAction.fadeAlpha(to: 0.3, duration: 1.0)
        ])
        glowEffect.run(SKAction.repeatForever(pulse))
    }

    func addDataPipes() {
        // 添加垂直的数据管道
        for i in 0..<4 {
            let pipeWidth: CGFloat = 3
            let pipeHeight = size.height * 0.6
            let pipe = SKShapeNode(rectOf: CGSize(width: pipeWidth, height: pipeHeight))
            pipe.fillColor = neonGreen.withAlphaComponent(0.4)
            pipe.strokeColor = neonBlue
            pipe.lineWidth = 1
            pipe.position = CGPoint(x: size.width - 50 + CGFloat(i * 20), y: size.height * 0.3)
            pipe.zPosition = -5.5
            addChild(pipe)

            // 添加流动的数据点
            for j in 0..<3 {
                let dataPoint = SKShapeNode(circleOfRadius: 1.5)
                dataPoint.fillColor = neonPink
                dataPoint.strokeColor = SKColor.white
                dataPoint.lineWidth = 0.5
                dataPoint.position = CGPoint(x: 0, y: -pipeHeight/2)
                pipe.addChild(dataPoint)

                // 数据点向上流动动画
                let moveUp = SKAction.moveBy(x: 0, y: pipeHeight, duration: 2.0)
                let reset = SKAction.run {
                    dataPoint.position = CGPoint(x: 0, y: -pipeHeight/2)
                }
                let sequence = SKAction.sequence([moveUp, reset])
                let delayedStart = SKAction.wait(forDuration: Double(j) * 0.7)
                dataPoint.run(SKAction.sequence([delayedStart, SKAction.repeatForever(sequence)]))
            }
        }
    }

    func addHolographicElements() {
        // 添加全息投影网格
        let gridSize: CGFloat = 30
        let cols = Int(size.width / gridSize) + 1
        let rows = Int(size.height / gridSize) + 1

        for row in 0..<rows {
            for col in 0..<cols {
                if (row + col) % 3 == 0 { // 只在部分位置添加网格点
                    let gridPoint = SKShapeNode(circleOfRadius: 0.8)
                    gridPoint.fillColor = neonPurple.withAlphaComponent(0.3)
                    gridPoint.strokeColor = neonBlue.withAlphaComponent(0.5)
                    gridPoint.lineWidth = 0.3
                    gridPoint.position = CGPoint(x: CGFloat(col) * gridSize, y: CGFloat(row) * gridSize)
                    gridPoint.zPosition = -5
                    addChild(gridPoint)

                    // 全息闪烁效果
                    let hologramBlink = SKAction.sequence([
                        SKAction.fadeAlpha(to: 0.8, duration: Double.random(in: 0.5...2.0)),
                        SKAction.fadeAlpha(to: 0.2, duration: Double.random(in: 0.5...2.0))
                    ])
                    gridPoint.run(SKAction.repeatForever(hologramBlink))
                }
            }
        }
    }

    func addMatrixRain() {
        // 创建数字雨效果
        let rainEmitter = SKEmitterNode()
        rainEmitter.particleTexture = createMatrixParticleTexture()
        rainEmitter.particleBirthRate = 50
        rainEmitter.particleLifetime = 3.0
        rainEmitter.particlePositionRange = CGVector(dx: size.width, dy: 0)
        rainEmitter.particleSpeed = 100
        rainEmitter.particleSpeedRange = 50
        rainEmitter.particleAlpha = 0.3
        rainEmitter.particleAlphaRange = 0.2
        rainEmitter.particleColor = neonGreen
        rainEmitter.particleColorBlendFactor = 1.0
        rainEmitter.position = CGPoint(x: size.width/2, y: size.height + 50)
        rainEmitter.particlePosition = CGPoint(x: 0, y: 50)
        addChild(rainEmitter)
    }

    func createHUDPanel() {
        // 创建HUD背景面板
        let panelWidth: CGFloat = 160
        let panelHeight: CGFloat = 180
        let panel = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 8)
        panel.fillColor = SKColor(red: 0.05, green: 0.05, blue: 0.15, alpha: 0.9)
        panel.strokeColor = neonBlue
        panel.lineWidth = 2
        panel.glowWidth = 1
        panel.position = CGPoint(x: size.width - panelWidth/2 - 20, y: size.height - panelHeight/2 - 20)
        addChild(panel)

        // 添加HUD装饰边框
        let border = SKShapeNode(rectOf: CGSize(width: panelWidth - 10, height: panelHeight - 10), cornerRadius: 5)
        border.fillColor = .clear
        border.strokeColor = neonPurple.withAlphaComponent(0.5)
        border.lineWidth = 1
        border.position = panel.position
        addChild(border)

        // 添加数据流装饰
        for i in 0..<5 {
            let dataStream = SKShapeNode(rectOf: CGSize(width: 2, height: 10))
            dataStream.fillColor = neonGreen.withAlphaComponent(0.7)
            dataStream.position = CGPoint(x: size.width - 30 - CGFloat(i * 25), y: size.height - 200)
            addChild(dataStream)

            // 数据流动画
            let moveUp = SKAction.moveBy(x: 0, y: 50, duration: 1.0)
            let fadeOut = SKAction.fadeOut(withDuration: 1.0)
            let reset = SKAction.run { [weak self] in
                guard let self = self else { return }
                dataStream.position.y = self.size.height - 200
                dataStream.alpha = 1.0
            }
            let sequence = SKAction.sequence([moveUp, fadeOut, reset])
            dataStream.run(SKAction.repeatForever(sequence))
        }
    }

    func addHUDAnimations() {
        // 为HUD标签添加闪烁效果
        let blink = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.7, duration: 0.5),
            SKAction.fadeAlpha(to: 1.0, duration: 0.5)
        ])

        scoreLabel.run(SKAction.repeatForever(blink))
        levelLabel.run(SKAction.repeatForever(SKAction.sequence([
            SKAction.fadeAlpha(to: 0.8, duration: 0.3),
            SKAction.fadeAlpha(to: 1.0, duration: 0.7)
        ])))
    }

    func addDynamicBackgroundEffects() {
        // 添加脉冲能量波
        let pulseRing = SKShapeNode(circleOfRadius: 10)
        pulseRing.fillColor = .clear
        pulseRing.strokeColor = neonPurple.withAlphaComponent(0.6)
        pulseRing.lineWidth = 2
        pulseRing.glowWidth = 1
        pulseRing.position = CGPoint(x: size.width/2, y: size.height/2)
        pulseRing.zPosition = -8
        addChild(pulseRing)

        // 脉冲动画
        let expand = SKAction.scale(by: 20.0, duration: 4.0)
        let fade = SKAction.fadeOut(withDuration: 4.0)
        let reset = SKAction.run {
            pulseRing.setScale(1.0)
            pulseRing.alpha = 1.0
        }
        let pulseSequence = SKAction.sequence([SKAction.group([expand, fade]), reset])
        pulseRing.run(SKAction.repeatForever(pulseSequence))

        // 添加浮动的几何图形
        for _ in 0..<8 {
            let shapeType = Int.random(in: 0...2)
            var shape: SKShapeNode

            switch shapeType {
            case 0:
                shape = SKShapeNode(circleOfRadius: CGFloat.random(in: 5...15))
            case 1:
                shape = SKShapeNode(rectOf: CGSize(width: CGFloat.random(in: 10...25), height: CGFloat.random(in: 10...25)))
            default:
                let path = CGMutablePath()
                path.addArc(center: CGPoint.zero, radius: CGFloat.random(in: 8...20), startAngle: 0, endAngle: .pi * 2, clockwise: true)
                shape = SKShapeNode(path: path)
            }

            shape.fillColor = [neonBlue, neonPurple, neonPink, neonGreen].randomElement()!.withAlphaComponent(0.3)
            shape.strokeColor = neonBlue.withAlphaComponent(0.5)
            shape.lineWidth = 1
            shape.position = CGPoint(x: CGFloat.random(in: 0...size.width), y: CGFloat.random(in: 0...size.height))
            shape.zPosition = -7
            addChild(shape)

            // 随机浮动动画
            let floatX = SKAction.moveBy(x: CGFloat.random(in: -30...30), y: 0, duration: Double.random(in: 3...6))
            let floatY = SKAction.moveBy(x: 0, y: CGFloat.random(in: -20...20), duration: Double.random(in: 4...8))
            let rotate = SKAction.rotate(byAngle: CGFloat.random(in: -1...1), duration: Double.random(in: 5...10))

            shape.run(SKAction.repeatForever(floatX.reversed()))
            shape.run(SKAction.repeatForever(floatY.reversed()))
            shape.run(SKAction.repeatForever(rotate))
        }
    }

    func createMatrixParticleTexture() -> SKTexture {
        // 创建简单的数字纹理
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20))
        let image = renderer.image { context in
            let characters = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
            let randomChar = characters[Int.random(in: 0..<characters.count)]

            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .bold),
                .foregroundColor: UIColor.green
            ]

            let size = randomChar.size(withAttributes: attributes)
            let point = CGPoint(x: (20 - size.width) / 2, y: (20 - size.height) / 2)
            randomChar.draw(at: point, withAttributes: attributes)
        }
        return SKTexture(image: image)
    }

    func setupUI() {
        // 创建HUD背景面板
        createHUDPanel()

        // 分数标签 - 赛伯朋克风格
        scoreLabel = SKLabelNode(fontNamed: "Courier-Bold")
        scoreLabel.text = "SCORE: 000000"
        scoreLabel.fontSize = 20
        scoreLabel.fontColor = neonGreen
        scoreLabel.position = CGPoint(x: size.width - 140, y: size.height - 45)
        scoreLabel.horizontalAlignmentMode = .left
        addChild(scoreLabel)

        // 等级标签
        levelLabel = SKLabelNode(fontNamed: "Courier-Bold")
        levelLabel.text = "LEVEL: 01"
        levelLabel.fontSize = 18
        levelLabel.fontColor = neonBlue
        levelLabel.position = CGPoint(x: size.width - 140, y: size.height - 75)
        levelLabel.horizontalAlignmentMode = .left
        addChild(levelLabel)

        // 清除行数标签
        linesLabel = SKLabelNode(fontNamed: "Courier-Bold")
        linesLabel.text = "LINES: 000"
        linesLabel.fontSize = 18
        linesLabel.fontColor = neonPurple
        linesLabel.position = CGPoint(x: size.width - 140, y: size.height - 105)
        linesLabel.horizontalAlignmentMode = .left
        addChild(linesLabel)

        // 生命标签
        livesLabel = SKLabelNode(fontNamed: "Courier-Bold")
        livesLabel.text = "LIVES: 3"
        livesLabel.fontSize = 18
        livesLabel.fontColor = neonPink
        livesLabel.position = CGPoint(x: size.width - 140, y: size.height - 135)
        livesLabel.horizontalAlignmentMode = .left
        addChild(livesLabel)

        // 连击标签 - 动态闪烁
        comboLabel = SKLabelNode(fontNamed: "Courier-Bold")
        comboLabel.text = "COMBO: x1"
        comboLabel.fontSize = 16
        comboLabel.fontColor = SKColor.yellow
        comboLabel.position = CGPoint(x: size.width - 140, y: size.height - 165)
        comboLabel.horizontalAlignmentMode = .left
        comboLabel.isHidden = true
        addChild(comboLabel)

        // 添加HUD动画效果
        addHUDAnimations()

        // 添加动态背景效果
        addDynamicBackgroundEffects()

        // 下一个方块标签
        nextPieceLabel = SKLabelNode(fontNamed: "Courier")
        nextPieceLabel.text = "NEXT:"
        nextPieceLabel.fontSize = 16
        nextPieceLabel.fontColor = neonBlue
        nextPieceLabel.position = CGPoint(x: size.width - 120, y: size.height - 200)
        nextPieceLabel.horizontalAlignmentMode = .left
        addChild(nextPieceLabel)

        // 下一个方块预览区域
        nextPiecePreview = SKNode()
        nextPiecePreview.position = CGPoint(x: size.width - 70, y: size.height - 250)
        addChild(nextPiecePreview)

        // 游戏结束标签 - 赛伯朋克风格
        gameOverLabel = SKLabelNode(fontNamed: "Courier")
        gameOverLabel.text = "SYSTEM CRASH\nGAME OVER\n\nTAP TO REBOOT"
        gameOverLabel.fontSize = 24
        gameOverLabel.fontColor = neonPink
        gameOverLabel.position = CGPoint(x: size.width/2, y: size.height/2)
        gameOverLabel.numberOfLines = 4
        gameOverLabel.horizontalAlignmentMode = .center
        gameOverLabel.isHidden = true
        addChild(gameOverLabel)

        // 游戏标语
        let sloganLabel = SKLabelNode(fontNamed: "Courier-Bold")
        sloganLabel.text = "消除代码，夺回未来。"
        sloganLabel.fontSize = 16
        sloganLabel.fontColor = neonPink
        sloganLabel.position = CGPoint(x: size.width/2, y: size.height - 30)
        sloganLabel.horizontalAlignmentMode = .center
        addChild(sloganLabel)

        // 添加标语闪烁效果
        let sloganBlink = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.5, duration: 1.0),
            SKAction.fadeAlpha(to: 1.0, duration: 1.0)
        ])
        sloganLabel.run(SKAction.repeatForever(sloganBlink))

        // 操作说明标签
        let instructionsLabel = SKLabelNode(fontNamed: "Courier")
        instructionsLabel.text = "CONTROLS:\nKEYS: ←→/AD MOVE ↑/W ROTATE ↓/S FAST DROP\nTOUCH: EDGES MOVE CENTER ROTATE\nBUTTONS: ←→ MOVE ↻ ROTATE ⚡ FAST DROP"
        instructionsLabel.fontSize = 10
        instructionsLabel.fontColor = SKColor.gray
        instructionsLabel.position = CGPoint(x: size.width/2, y: 40)
        instructionsLabel.numberOfLines = 3
        instructionsLabel.horizontalAlignmentMode = .center
        addChild(instructionsLabel)

        // 创建控制按钮
        setupControlButtons()
    }

    func setupControlButtons() {
        let buttonSize: CGFloat = 60.0
        let buttonSpacing: CGFloat = 70.0

        // 将按钮放在屏幕右下角，十字形布局
        let baseX = size.width - 120.0
        let baseY: CGFloat = 120.0

        // 左按钮 (向左移动)
        leftButton = createControlButton(size: buttonSize, arrowDirection: "←")
        leftButton.position = CGPoint(x: baseX - buttonSpacing, y: baseY)
        leftButton.name = "leftButton"
        addChild(leftButton)

        // 右按钮 (向右移动)
        rightButton = createControlButton(size: buttonSize, arrowDirection: "→")
        rightButton.position = CGPoint(x: baseX + buttonSpacing, y: baseY)
        rightButton.name = "rightButton"
        addChild(rightButton)

        // 上按钮 (旋转)
        upButton = createControlButton(size: buttonSize, arrowDirection: "↻")
        upButton.position = CGPoint(x: baseX, y: baseY + buttonSpacing)
        upButton.name = "upButton"
        addChild(upButton)

        // 下按钮 (快速落下)
        downButton = createControlButton(size: buttonSize, arrowDirection: "⚡")
        downButton.position = CGPoint(x: baseX, y: baseY - buttonSpacing)
        downButton.name = "downButton"
        addChild(downButton)
    }

    func createControlButton(size: CGFloat, arrowDirection: String) -> SKSpriteNode {
        // 创建圆形背景 - 赛伯朋克风格
        let background = SKShapeNode(circleOfRadius: size/2)
        background.fillColor = SKColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 0.8)
        background.strokeColor = neonBlue
        background.lineWidth = 3
        background.glowWidth = 1

        // 创建箭头标签 - 赛伯朋克字体
        let arrowLabel = SKLabelNode(fontNamed: "Courier")
        arrowLabel.text = arrowDirection
        arrowLabel.fontSize = size * 0.6
        arrowLabel.fontColor = neonGreen
        arrowLabel.verticalAlignmentMode = .center
        arrowLabel.horizontalAlignmentMode = .center

        // 创建按钮容器
        let button = SKSpriteNode(color: .clear, size: CGSize(width: size, height: size))
        button.addChild(background)
        button.addChild(arrowLabel)

        return button
    }

    func startNewGame() {
        // 重置游戏状态
        gameBoard = Array(repeating: Array(repeating: 0, count: boardWidth), count: boardHeight)
        score = 0
        level = 1
        linesCleared = 0
        lives = 3
        comboMultiplier = 1
        lastClearWasCombo = false
        gameRunning = true
        gameOverLabel.isHidden = true

        // 清除所有方块
        boardNode.children.filter { $0.name == "block" }.forEach { $0.removeFromParent() }

        // 生成第一个方块
        spawnNewPiece()
        updateUI()

        // 启动下落计时器
        startDropTimer()
    }

    func spawnNewPiece() {
        currentPiece = nextPiece ?? TetrisPiece.random()
        nextPiece = TetrisPiece.random()
        currentPiecePosition = CGPoint(x: 4, y: 0)

        // 显示下一个方块预览
        showNextPiecePreview()

        // 检查游戏是否结束（触顶）
        if !isValidPosition(piece: currentPiece!, position: currentPiecePosition) {
            loseLife()
        }
    }

    func showNextPiecePreview() {
        nextPiecePreview.children.forEach { $0.removeFromParent() }

        guard let piece = nextPiece else { return }

        for (row, pieceRow) in piece.shape.enumerated() {
            for (col, block) in pieceRow.enumerated() {
                if block == 1 {
                    let blockNode = SKShapeNode(rectOf: CGSize(width: blockSize * 0.8, height: blockSize * 0.8))
                    blockNode.fillColor = pieceColors[piece.type.rawValue]
                    blockNode.strokeColor = .white
                    blockNode.lineWidth = 1
                    blockNode.position = CGPoint(x: CGFloat(col) * blockSize * 0.8,
                                               y: -CGFloat(row) * blockSize * 0.8)
                    nextPiecePreview.addChild(blockNode)
                }
            }
        }
    }

    func startDropTimer() {
        dropTimer?.invalidate()
        let dropInterval = max(0.1, 1.0 - Double(level - 1) * 0.1)
        dropTimer = Timer.scheduledTimer(withTimeInterval: dropInterval, repeats: true) { [weak self] _ in
            self?.dropPiece()
        }
    }

    func dropPiece() {
        let newPosition = CGPoint(x: currentPiecePosition.x, y: currentPiecePosition.y + 1)
        if isValidPosition(piece: currentPiece!, position: newPosition) {
            currentPiecePosition = newPosition
            updateBoardDisplay()
        } else {
            placePiece()
            checkLines()
            spawnNewPiece()
        }
    }

    func movePiece(dx: Int, dy: Int) {
        let newPosition = CGPoint(x: currentPiecePosition.x + CGFloat(dx),
                                y: currentPiecePosition.y + CGFloat(dy))
        if isValidPosition(piece: currentPiece!, position: newPosition) {
            currentPiecePosition = newPosition
            updateBoardDisplay()
        }
    }

    func rotatePiece() {
        guard let piece = currentPiece else { return }
        let rotatedPiece = TetrisPiece(type: piece.type, rotation: (piece.rotation + 1) % 4)
        if isValidPosition(piece: rotatedPiece, position: currentPiecePosition) {
            currentPiece = rotatedPiece
            updateBoardDisplay()
        }
    }

    func isValidPosition(piece: TetrisPiece, position: CGPoint) -> Bool {
        for (row, pieceRow) in piece.shape.enumerated() {
            for (col, block) in pieceRow.enumerated() {
                if block == 1 {
                    let boardX = Int(position.x) + col
                    let boardY = Int(position.y) + row

                    // 检查边界
                    if boardX < 0 || boardX >= boardWidth || boardY >= boardHeight {
                        return false
                    }

                    // 检查是否与现有方块碰撞
                    if boardY >= 0 && gameBoard[boardY][boardX] != 0 {
                        return false
                    }
                }
            }
        }
        return true
    }

    func placePiece() {
        guard let piece = currentPiece else { return }

        for (row, pieceRow) in piece.shape.enumerated() {
            for (col, block) in pieceRow.enumerated() {
                if block == 1 {
                    let boardX = Int(currentPiecePosition.x) + col
                    let boardY = Int(currentPiecePosition.y) + row
                    if boardY >= 0 {
                        gameBoard[boardY][boardX] = piece.type.rawValue + 1
                    }
                }
            }
        }
    }

    func checkLines() {
        var linesToRemove = [Int]()

        for row in 0..<boardHeight {
            if gameBoard[row].allSatisfy({ $0 != 0 }) {
                linesToRemove.append(row)
            }
        }

        if !linesToRemove.isEmpty {
            // 创建清除行的粒子效果
            for row in linesToRemove {
                createLineClearEffect(forRow: row)
            }

            // 延迟清除行，给粒子效果显示时间
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self else { return }

                // 清除完整行
                for row in linesToRemove.reversed() {
                    self.gameBoard.remove(at: row)
                    self.gameBoard.insert(Array(repeating: 0, count: self.boardWidth), at: 0)
                }

                // 赛伯朋克计分系统
                let basePoints = [0, 100, 300, 500, 800][min(linesToRemove.count, 4)] // 单行100，双行300，三行500，四行800
                var totalPoints = basePoints * self.comboMultiplier // 连续消除加成

                // 速度加成（如果是通过快速下落完成的）
                if self.wasQuickDrop {
                    totalPoints += 50
                    self.wasQuickDrop = false
                }

                self.score += totalPoints
                self.linesCleared += linesToRemove.count
                self.level = self.linesCleared / 10 + 1

                // 更新连击倍数
                if self.lastClearWasCombo {
                    self.comboMultiplier += 1
                } else {
                    self.comboMultiplier = 2
                }
                self.lastClearWasCombo = true

                self.updateUI()
                self.updateBoardDisplay()
                self.startDropTimer() // 重新启动计时器以适应新等级
            }
        } else {
            // 没有清除行，重置连击
            comboMultiplier = 1
            lastClearWasCombo = false
            updateUI()
        }
    }

    func createLineClearEffect(forRow row: Int) {
        // 为每一列创建粒子效果
        for col in 0..<boardWidth {
            let particle = SKShapeNode(rectOf: CGSize(width: blockSize, height: blockSize))
            particle.fillColor = pieceColors[gameBoard[row][col] - 1]
            particle.strokeColor = neonBlue
            particle.lineWidth = 2
            particle.glowWidth = 1
            particle.position = CGPoint(x: CGFloat(col) * blockSize,
                                      y: CGFloat(boardHeight - 1 - row) * blockSize)
            particle.name = "particle"
            boardNode.addChild(particle)

            // 创建爆炸效果和能量波
            let scaleAction = SKAction.scale(by: 2.0, duration: 0.15)
            let colorAction = SKAction.run { [weak self] in
                guard let self = self else { return }
                particle.fillColor = SKColor.white
                particle.strokeColor = self.neonPink
            }
            let fadeAction = SKAction.fadeOut(withDuration: 0.3)
            let removeAction = SKAction.removeFromParent()

            let sequence = SKAction.sequence([scaleAction, colorAction, fadeAction, removeAction])
            particle.run(sequence)
        }

        // 添加全屏冲击波效果
        createShockwaveEffect(forRow: row)

        // 添加数字雨增强效果
        enhanceMatrixRain()
    }

    func createShockwaveEffect(forRow row: Int) {
        let shockwave = SKShapeNode(circleOfRadius: 5)
        shockwave.fillColor = .clear
        shockwave.strokeColor = neonGreen
        shockwave.lineWidth = 3
        shockwave.glowWidth = 2
        shockwave.position = CGPoint(x: CGFloat(boardWidth/2) * blockSize,
                                   y: CGFloat(boardHeight - 1 - row) * blockSize)
        shockwave.zPosition = 10
        boardNode.addChild(shockwave)

        // 冲击波动画
        let expand = SKAction.scale(by: 15.0, duration: 0.5)
        let fade = SKAction.fadeOut(withDuration: 0.5)
        let remove = SKAction.removeFromParent()
        let sequence = SKAction.group([expand, fade])
        shockwave.run(SKAction.sequence([sequence, remove]))
    }

    func enhanceMatrixRain() {
        // 清除行时增强矩阵雨效果
        let extraRain = SKEmitterNode()
        extraRain.particleTexture = createMatrixParticleTexture()
        extraRain.particleBirthRate = 100
        extraRain.particleLifetime = 2.0
        extraRain.particlePositionRange = CGVector(dx: size.width, dy: 0)
        extraRain.particleSpeed = 200
        extraRain.particleSpeedRange = 100
        extraRain.particleAlpha = 0.8
        extraRain.particleAlphaRange = 0.3
        extraRain.particleColor = neonPink
        extraRain.particleColorBlendFactor = 1.0
        extraRain.position = CGPoint(x: size.width/2, y: size.height + 50)
        extraRain.particlePosition = CGPoint(x: 0, y: 50)
        addChild(extraRain)

        // 3秒后移除额外雨效
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            extraRain.removeFromParent()
        }
    }

    func updateBoardDisplay() {
        // 清除现有的方块显示
        boardNode.children.filter { $0.name == "block" }.forEach { $0.removeFromParent() }

        // 显示固定在游戏板上的方块
        for row in 0..<boardHeight {
            for col in 0..<boardWidth {
                if gameBoard[row][col] != 0 {
                    let blockNode = SKShapeNode(rectOf: CGSize(width: blockSize, height: blockSize))
                    blockNode.fillColor = pieceColors[gameBoard[row][col] - 1]
                    blockNode.strokeColor = .white
                    blockNode.lineWidth = 1
                    blockNode.position = CGPoint(x: CGFloat(col) * blockSize, y: CGFloat(boardHeight - 1 - row) * blockSize)
                    blockNode.name = "block"
                    boardNode.addChild(blockNode)
                }
            }
        }

        // 显示当前下落的方块
        if let piece = currentPiece {
            for (row, pieceRow) in piece.shape.enumerated() {
                for (col, block) in pieceRow.enumerated() {
                    if block == 1 {
                        let boardX = Int(currentPiecePosition.x) + col
                        let boardY = Int(currentPiecePosition.y) + row
                        if boardY >= 0 {
                            let blockNode = SKShapeNode(rectOf: CGSize(width: blockSize, height: blockSize))
                            blockNode.fillColor = pieceColors[piece.type.rawValue]
                            blockNode.strokeColor = neonBlue
                            blockNode.lineWidth = 2
                            blockNode.glowWidth = 1
                            blockNode.position = CGPoint(x: CGFloat(boardX) * blockSize,
                                                       y: CGFloat(boardHeight - 1 - boardY) * blockSize)
                            blockNode.name = "block"
                            boardNode.addChild(blockNode)

                            // 添加下落轨迹效果
                            addFallingTrailEffect(at: blockNode.position, color: pieceColors[piece.type.rawValue])
                        }
                    }
                }
            }
        }
    }

    func updateUI() {
        scoreLabel.text = String(format: "SCORE: %06d", score)
        levelLabel.text = String(format: "LEVEL: %02d", level)
        linesLabel.text = String(format: "LINES: %03d", linesCleared)
        livesLabel.text = "LIVES: \(lives)"

        if comboMultiplier > 1 {
            comboLabel.text = "COMBO: x\(comboMultiplier)"
            comboLabel.isHidden = false
        } else {
            comboLabel.isHidden = true
        }
    }

    func loseLife() {
        lives -= 1
        updateUI()

        if lives <= 0 {
            gameOver()
        } else {
            // 清除所有方块，重新开始
            gameBoard = Array(repeating: Array(repeating: 0, count: boardWidth), count: boardHeight)
            boardNode.children.filter { $0.name == "block" }.forEach { $0.removeFromParent() }

            // 显示生命损失动画
            showLifeLostAnimation()

            // 重新生成方块
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.spawnNewPiece()
            }
        }
    }

    func showLifeLostAnimation() {
        let lifeLostLabel = SKLabelNode(fontNamed: "Courier")
        lifeLostLabel.text = "LIFE LOST!"
        lifeLostLabel.fontSize = 30
        lifeLostLabel.fontColor = neonPink
        lifeLostLabel.position = CGPoint(x: size.width/2, y: size.height/2)
        addChild(lifeLostLabel)

        let fadeOut = SKAction.fadeOut(withDuration: 1.0)
        let remove = SKAction.removeFromParent()
        lifeLostLabel.run(SKAction.sequence([fadeOut, remove]))
    }

    func gameOver() {
        gameRunning = false
        dropTimer?.invalidate()

        // 显示赛伯朋克崩溃动画
        showSystemCrashAnimation()

        // 延迟显示游戏结束标签
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.gameOverLabel.isHidden = false
        }
    }

    func showSystemCrashAnimation() {
        // 创建崩溃粒子效果
        for _ in 0..<50 {
            let particle = SKShapeNode(circleOfRadius: 2)
            particle.fillColor = SKColor.red
            particle.strokeColor = neonPink
            particle.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                      y: CGFloat.random(in: 0...size.height))

            let moveAction = SKAction.move(by: CGVector(dx: CGFloat.random(in: -100...100),
                                                       dy: CGFloat.random(in: -100...100)), duration: 2.0)
            let fadeAction = SKAction.fadeOut(withDuration: 2.0)
            let removeAction = SKAction.removeFromParent()

            particle.run(SKAction.group([moveAction, fadeAction]))
            particle.run(SKAction.sequence([SKAction.wait(forDuration: 2.0), removeAction]))

            addChild(particle)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        let location = touch.location(in: self)

        // 重新开始游戏
        if !gameRunning && gameOverLabel.contains(location) {
            startNewGame()
            return
        }

        // 检查是否点击了控制按钮
        if handleButtonPress(at: location) {
            return
        }

        // 如果游戏正在运行，处理触摸控制
        if gameRunning {
            // 游戏控制区域
            let controlAreaWidth: CGFloat = 100
            let leftControlRect = CGRect(x: 0, y: 0, width: controlAreaWidth, height: size.height)
            let rightControlRect = CGRect(x: size.width - controlAreaWidth, y: 0, width: controlAreaWidth, height: size.height)

            if leftControlRect.contains(location) {
                // 左移
                movePiece(dx: -1, dy: 0)
            } else if rightControlRect.contains(location) {
                // 右移
                movePiece(dx: 1, dy: 0)
            } else if location.y < size.height / 2 {
                // 下半部分触摸旋转
                rotatePiece()
            } else {
                // 上半部分触摸快速下落
                dropToBottom()
            }
        }
    }

    func handleButtonPress(at location: CGPoint) -> Bool {
        // 检查左按钮
        if leftButton.contains(location) {
            if gameRunning {
                movePiece(dx: -1, dy: 0)
                animateButtonPress(leftButton)
            }
            return true
        }

        // 检查右按钮
        if rightButton.contains(location) {
            if gameRunning {
                movePiece(dx: 1, dy: 0)
                animateButtonPress(rightButton)
            }
            return true
        }

        // 检查上按钮
        if upButton.contains(location) {
            if gameRunning {
                rotatePiece()
                animateButtonPress(upButton)
            }
            return true
        }

        // 检查下按钮
        if downButton.contains(location) {
            if gameRunning {
                dropToBottom()
                animateButtonPress(downButton)
            }
            return true
        }

        return false
    }

    func animateButtonPress(_ button: SKSpriteNode) {
        // 添加按下动画效果
        let scaleDown = SKAction.scale(by: 0.9, duration: 0.1)
        let scaleUp = SKAction.scale(by: 1/0.9, duration: 0.1)
        let sequence = SKAction.sequence([scaleDown, scaleUp])
        button.run(sequence)
    }

    func dropToBottom() {
        wasQuickDrop = true // 标记为快速下落，用于加分
        while isValidPosition(piece: currentPiece!, position: CGPoint(x: currentPiecePosition.x, y: currentPiecePosition.y + 1)) {
            currentPiecePosition.y += 1
        }
        updateBoardDisplay()
        placePiece()
        checkLines()
        spawnNewPiece()
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        guard gameRunning else { return }

        for press in presses {
            // 首先尝试使用keyCode (iOS 13.4+)
            switch press.key?.keyCode {
            case .keyboardLeftArrow:
                movePiece(dx: -1, dy: 0)
            case .keyboardRightArrow:
                movePiece(dx: 1, dy: 0)
            case .keyboardDownArrow:
                dropPiece()
            case .keyboardUpArrow:
                rotatePiece()
            case .keyboardA:
                movePiece(dx: -1, dy: 0)
            case .keyboardD:
                movePiece(dx: 1, dy: 0)
            case .keyboardS:
                dropPiece()
            case .keyboardW:
                rotatePiece()
            case .keyboardSpacebar:
                dropToBottom()
            default:
                // 如果keyCode不匹配，尝试使用characters
                if let characters = press.key?.characters {
                    switch characters.lowercased() {
                    case "a":
                        movePiece(dx: -1, dy: 0)
                    case "d":
                        movePiece(dx: 1, dy: 0)
                    case "s":
                        dropPiece()
                    case "w":
                        rotatePiece()
                    case " ":
                        dropToBottom()
                    default:
                        break
                    }
                }
            }
        }
    }

    func addFallingTrailEffect(at position: CGPoint, color: SKColor) {
        let trail = SKShapeNode(circleOfRadius: blockSize/4)
        trail.fillColor = color.withAlphaComponent(0.6)
        trail.strokeColor = color
        trail.lineWidth = 1
        trail.glowWidth = 1
        trail.position = position
        trail.zPosition = -2
        boardNode.addChild(trail)

        // 轨迹动画：逐渐变小并消失
        let scaleDown = SKAction.scale(by: 0.3, duration: 0.3)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let remove = SKAction.removeFromParent()
        let sequence = SKAction.group([scaleDown, fadeOut])
        trail.run(SKAction.sequence([sequence, remove]))
    }

    override func update(_ currentTime: TimeInterval) {
        // 游戏逻辑在定时器中处理
    }
}
