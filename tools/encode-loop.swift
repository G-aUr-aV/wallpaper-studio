import AVFoundation
import ImageIO
// encode-loop <dir> <out.mp4> <fps>: every jpg in name order, as one HEVC loop
let a=CommandLine.arguments,dir=a[1],out=URL(fileURLWithPath:a[2]),fps=Int32(a[3])!
let fs=try FileManager.default.contentsOfDirectory(atPath:dir).filter{$0.hasSuffix(".jpg")}.sorted()
if FileManager.default.fileExists(atPath:out.path){try FileManager.default.removeItem(at:out)}
func img(_ n:String)->CGImage{CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(URL(fileURLWithPath:dir+"/"+n) as CFURL,nil)!,0,nil)!}
let g=img(fs[0]),W=g.width & ~1,H=g.height & ~1,cs=CGColorSpace(name:CGColorSpace.sRGB)!,bi=CGImageAlphaInfo.premultipliedFirst.rawValue|CGBitmapInfo.byteOrder32Little.rawValue
let w=try AVAssetWriter(outputURL:out,fileType:.mp4),inp=AVAssetWriterInput(mediaType:.video,outputSettings:[AVVideoCodecKey:AVVideoCodecType.hevc,AVVideoWidthKey:W,AVVideoHeightKey:H,AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:26_000_000],AVVideoColorPropertiesKey:[AVVideoColorPrimariesKey:AVVideoColorPrimaries_ITU_R_709_2,AVVideoTransferFunctionKey:AVVideoTransferFunction_ITU_R_709_2,AVVideoYCbCrMatrixKey:AVVideoYCbCrMatrix_ITU_R_709_2]])
let ad=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:inp,sourcePixelBufferAttributes:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,kCVPixelBufferWidthKey as String:W,kCVPixelBufferHeightKey as String:H])
w.add(inp);w.startWriting();w.startSession(atSourceTime:.zero)
for(i,n)in fs.enumerated(){autoreleasepool{while !inp.isReadyForMoreMediaData{usleep(1000)};var pb:CVPixelBuffer?;CVPixelBufferPoolCreatePixelBuffer(nil,ad.pixelBufferPool!,&pb);let p=pb!;CVPixelBufferLockBaseAddress(p,[]);let c=CGContext(data:CVPixelBufferGetBaseAddress(p),width:W,height:H,bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(p),space:cs,bitmapInfo:bi)!;c.draw(img(n),in:CGRect(x:0,y:0,width:W,height:H));CVPixelBufferUnlockBaseAddress(p,[]);ad.append(p,withPresentationTime:CMTime(value:CMTimeValue(i),timescale:fps))}}
inp.markAsFinished();let s=DispatchSemaphore(value:0);w.finishWriting{s.signal()};s.wait();print(w.status == .completed ? "ok":"FAILED \(String(describing:w.error))",fs.count,"frames",W,"x",H)
