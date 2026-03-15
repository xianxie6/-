//
//  ShiGuangMapView.swift
//  EchoMemory
//
//  时光地图 - 顶部展示，图片放入 Assets.xcassets/ShiGuangMap.imageset/
//

import SwiftUI
import UIKit

struct ShiGuangMapView: View {
    var body: some View {
        Group {
            if UIImage(named: "ShiGuangMap") != nil {
                Image("ShiGuangMap")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
            } else {
                Text("时光")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
    }
}
