//
//  TetrisPiece.swift
//  TTS
//
//  Created by ZhangShengYuan on 2025/9/24.
//

import Foundation

enum TetrisPieceType: Int {
    case I, O, T, S, Z, J, L
}

struct TetrisPiece {
    let type: TetrisPieceType
    let rotation: Int
    var shape: [[Int]]

    init(type: TetrisPieceType, rotation: Int = 0) {
        self.type = type
        self.rotation = rotation
        self.shape = TetrisPiece.getShape(for: type, rotation: rotation)
    }

    static func getShape(for type: TetrisPieceType, rotation: Int) -> [[Int]] {
        let shapes = TetrisPiece.getAllShapes()[type.rawValue]
        return shapes[rotation % shapes.count]
    }

    static func getAllShapes() -> [[[[Int]]]] {
        return [
            // I 形
            [
                [[0,0,0,0],
                 [1,1,1,1],
                 [0,0,0,0],
                 [0,0,0,0]],

                [[0,0,1,0],
                 [0,0,1,0],
                 [0,0,1,0],
                 [0,0,1,0]],

                [[0,0,0,0],
                 [0,0,0,0],
                 [1,1,1,1],
                 [0,0,0,0]],

                [[0,1,0,0],
                 [0,1,0,0],
                 [0,1,0,0],
                 [0,1,0,0]]
            ],
            // O 形
            [
                [[0,1,1,0],
                 [0,1,1,0],
                 [0,0,0,0]],

                [[0,1,1,0],
                 [0,1,1,0],
                 [0,0,0,0]],

                [[0,1,1,0],
                 [0,1,1,0],
                 [0,0,0,0]],

                [[0,1,1,0],
                 [0,1,1,0],
                 [0,0,0,0]]
            ],
            // T 形
            [
                [[0,1,0],
                 [1,1,1],
                 [0,0,0]],

                [[0,1,0],
                 [0,1,1],
                 [0,1,0]],

                [[0,0,0],
                 [1,1,1],
                 [0,1,0]],

                [[0,1,0],
                 [1,1,0],
                 [0,1,0]]
            ],
            // S 形
            [
                [[0,1,1],
                 [1,1,0],
                 [0,0,0]],

                [[0,1,0],
                 [0,1,1],
                 [0,0,1]],

                [[0,0,0],
                 [0,1,1],
                 [1,1,0]],

                [[1,0,0],
                 [1,1,0],
                 [0,1,0]]
            ],
            // Z 形
            [
                [[1,1,0],
                 [0,1,1],
                 [0,0,0]],

                [[0,0,1],
                 [0,1,1],
                 [0,1,0]],

                [[0,0,0],
                 [1,1,0],
                 [0,1,1]],

                [[0,1,0],
                 [1,1,0],
                 [1,0,0]]
            ],
            // J 形
            [
                [[1,0,0],
                 [1,1,1],
                 [0,0,0]],

                [[0,1,1],
                 [0,1,0],
                 [0,1,0]],

                [[0,0,0],
                 [1,1,1],
                 [0,0,1]],

                [[0,1,0],
                 [0,1,0],
                 [1,1,0]]
            ],
            // L 形
            [
                [[0,0,1],
                 [1,1,1],
                 [0,0,0]],

                [[0,1,0],
                 [0,1,0],
                 [0,1,1]],

                [[0,0,0],
                 [1,1,1],
                 [1,0,0]],

                [[1,1,0],
                 [0,1,0],
                 [0,1,0]]
            ]
        ]
    }

    static func random() -> TetrisPiece {
        let randomType = TetrisPieceType(rawValue: Int.random(in: 0...6))!
        return TetrisPiece(type: randomType, rotation: 0)
    }
}
