import CoreImage
import Foundation

let context=CIContext(options:[.cacheIntermediates:false])
let srgb=CGColorSpace(name:CGColorSpace.sRGB)!
let root=URL(fileURLWithPath:FileManager.default.currentDirectoryPath)
for arg in CommandLine.arguments.dropFirst() {
    try autoreleasepool {
        let w=Int(arg)!
        let src=CIImage(contentsOf:root.appendingPathComponent("base/v05/Dry.png"))!
        let scale=CGFloat(w)/src.extent.width
        let height=(src.extent.height*scale).rounded()
        let up=src.applyingFilter("CILanczosScaleTransform",parameters:["inputScale":scale,"inputAspectRatio":1.0])
        // Restore line contrast only where there is underlying texture. Protect
        // uniform areas and limit amplification of already strong ink edges.
        let edge=up.clampedToExtent().applyingFilter("CIEdges",parameters:["inputIntensity":2.4])
            .applyingFilter("CIColorControls",parameters:["inputSaturation":0,"inputContrast":1.12])
            .applyingFilter("CIGaussianBlur",parameters:["inputRadius":0.38*scale])
        let high=up.clampedToExtent().applyingFilter("CISharpenLuminance",parameters:["inputSharpness":0.43,"inputRadius":0.54*scale])
        let final=high.applyingFilter("CIBlendWithMask",parameters:[kCIInputBackgroundImageKey:up,kCIInputMaskImageKey:edge])
        let out=final.cropped(to:CGRect(x:0,y:0,width:CGFloat(w),height:height))
        try context.writePNGRepresentation(of:out,to:root.appendingPathComponent("base/v05/Plate-\(w).png"),format:.RGBA8,colorSpace:srgb)
        print("Texture",w,height)
    }
}
