import AppKit
import AVFoundation
// live-wallpaper <video.mp4>          plays the loop behind the desktop icons until you quit it (Ctrl-C)
// live-wallpaper --check <video.mp4>  plays it without showing a window and reports whether it moves and loops
let args=Array(CommandLine.arguments.dropFirst()),check=args.first=="--check"
guard let path=args.last,FileManager.default.fileExists(atPath:path) else{print("usage: live-wallpaper [--check] video.mp4");exit(1)}
let app=NSApplication.shared;app.setActivationPolicy(.accessory)
let item=AVPlayerItem(url:URL(fileURLWithPath:path)),player=AVQueuePlayer(),loop=AVPlayerLooper(player:player,templateItem:item);player.isMuted=true;player.preventsDisplaySleepDuringVideoPlayback=false
var wins:[NSWindow]=[]
for s in NSScreen.screens{let w=NSWindow(contentRect:s.frame,styleMask:.borderless,backing:.buffered,defer:false);w.level=NSWindow.Level(rawValue:Int(CGWindowLevelForKey(.desktopWindow)));w.collectionBehavior=[.canJoinAllSpaces,.stationary,.ignoresCycle];w.ignoresMouseEvents=true;w.isReleasedWhenClosed=false;let v=NSView(frame:NSRect(origin:.zero,size:s.frame.size));v.wantsLayer=true;let l=AVPlayerLayer(player:player);l.frame=v.bounds;l.videoGravity = .resizeAspectFill;l.autoresizingMask=[.layerWidthSizable,.layerHeightSizable];v.layer!.addSublayer(l);w.contentView=v;if !check{w.orderBack(nil)};wins.append(w)}
// stop drawing when nothing of the desktop is visible, or in Low Power Mode
func tick(){let seen=check||wins.contains{$0.occlusionState.contains(.visible)};if seen && !ProcessInfo.processInfo.isLowPowerModeEnabled{player.play()}else{player.pause()}}
let t=Timer.scheduledTimer(withTimeInterval:2,repeats:true){_ in tick()};tick()
if check{Timer.scheduledTimer(withTimeInterval:11,repeats:false){_ in print("status",player.currentItem?.status.rawValue ?? -1,"(1 = ready)  loops",loop.loopCount,"  time",String(format:"%.2f",player.currentTime().seconds),"  screens",wins.count);exit(0)}}
withExtendedLifetime((loop,t)){app.run()}
