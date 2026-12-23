import Foundation
import ImageIO
import UniformTypeIdentifiers
// pack <dir> <out.heic>: hero first, then the day; each picture gets its clock time
let dir=CommandLine.arguments[1],out=URL(fileURLWithPath:CommandLine.arguments[2])
let T:[Double]=[21.4,22.2,23.0,23.6,0,1.2,2.4,3.6,4.6,5.4,6.2,7.0,7.9,8.9,9.9,10.9,12,13.1,14.1,15.2,16.1,17.0,17.7,18.3,18.8,19.3,19.9,20.7]
// drawn hour -> clock hour, so sunrise and sunset sit near the yearly average in north India
let mp:[(Double,Double)]=[(0,0),(4.3,5.0),(5.7,6.25),(7.4,7.8),(12,12),(15.8,15.6),(18.9,18.5),(20.1,19.7),(21,20.7),(24,24)]
func clock(_ t:Double)->Double{for i in 1..<mp.count where t<=mp[i].0{let a=mp[i-1],b=mp[i];return a.1+(b.1-a.1)*(t-a.0)/(b.0-a.0)};return t}
func name(_ t:Double)->String{t==t.rounded() && (t==0||t==12) ? "d\(Int(t)).png" : "d\(t).png"}
let sRGB=CGColorSpace(name:CGColorSpace.sRGB)!
let ti=T.enumerated().map{["i":$0.offset,"t":clock($0.element)/24] as [String:Any]}
let pl:[String:Any]=["ap":["l":T.firstIndex(of:8.9)!,"d":0],"ti":ti]
let b64=try PropertyListSerialization.data(fromPropertyList:pl,format:.binary,options:0).base64EncodedString()
let md=CGImageMetadataCreateMutable()
guard CGImageMetadataRegisterNamespaceForPrefix(md,"http://ns.apple.com/namespace/1.0/" as CFString,"apple_desktop" as CFString,nil),
 let tag=CGImageMetadataTagCreate("http://ns.apple.com/namespace/1.0/" as CFString,"apple_desktop" as CFString,"h24" as CFString,.string,b64 as CFString),
 CGImageMetadataSetTagWithPath(md,nil,"apple_desktop:h24" as CFString,tag) else{fatalError("metadata")}
let d=CGImageDestinationCreateWithURL(out as CFURL,UTType.heic.identifier as CFString,T.count,nil)!
let o=[kCGImageDestinationLossyCompressionQuality:0.86] as CFDictionary
for(i,t)in T.enumerated(){let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:dir+"/"+name(t)) as CFURL,nil)!;var g=CGImageSourceCreateImageAtIndex(s,0,nil)!;g=g.copy(colorSpace:sRGB) ?? g
 if i==0{CGImageDestinationAddImageAndMetadata(d,g,md,o)}else{CGImageDestinationAddImage(d,g,o)}}
print(CGImageDestinationFinalize(d) ? "packed" : "FAILED");for t in T.sorted(){let c=clock(t);print(String(format:"%02d:%02d",Int(c),Int((c-floor(c))*60)),name(t),terminator:"  ")};print()
