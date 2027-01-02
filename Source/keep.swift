// Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
import Foundation

// 下载列表⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的备份和修复。不依赖界面，便于单独测试
enum ListStore{
 static var sound=false
 enum Origin:Equatable{case normal,none,partial(Int),backup(Date),lost}
 static func folder(_ db:URL)->URL{db.deletingLastPathComponent().appendingPathComponent("Backups")}
 private static let form={()->DateFormatter in let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.timeZone=TimeZone(identifier:"UTC");f.dateFormat="yyyyMMdd-HHmmss";return f}()
 // 从新到旧
 static func all(_ db:URL)->[(date:Date,file:URL)]{
  ((try? FileManager.default.contentsOfDirectory(at:folder(db),includingPropertiesForKeys:nil)) ?? []).compactMap{f in
   let n=f.deletingPathExtension().lastPathComponent;guard f.pathExtension=="json",n.hasPrefix("items-"),let d=form.date(from:String(n.dropFirst(6))) else{return nil};return (d,f)
  }.sorted{$0.date>$1.date}
 }
 // 留最新的⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 6 份，再加最近 7 天每天最后一份，其余删掉
 static func extra(_ dates:[Date],_ now:Date)->[Date]{
  let l=dates.sorted(by:>);var keep=Set(l.prefix(6)),days=Set<Int>()
  for d in l where now.timeIntervalSince(d)<7*86400{if days.insert(Int(d.timeIntervalSince1970/86400)).inserted{keep.insert(d)}}
  return l.filter{!keep.contains($0)}
 }
 private static func write(_ d:Data,_ to:URL)->Bool{
  let fm=FileManager.default;try? fm.createDirectory(at:to.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
  let tmp=to.appendingPathExtension("new");try? fm.removeItem(at:tmp);guard fm.createFile(atPath:tmp.path,contents:d,attributes:[.posixPermissions:0o600]) else{return false}
  if rename(tmp.path,to.path) != 0{try? fm.removeItem(at:tmp);return false};return true
 }
 // 最近一份⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠超过一小时、内容又有变化时才再存。空列表不存，免得把有用的挤掉
 // drop⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠ 是不留记录的任务，不写进备份
 static func keep(_ db:URL,_ now:Date=Date(),drop:Set<String>=[]){
  let old=all(db);guard old.first.map({now.timeIntervalSince($0.date)>=3600 || $0.date>now}) ?? true,var d=try? Data(contentsOf:db),d.count>2 else{return}
  if !drop.isEmpty{guard let a=(try? JSONSerialization.jsonObject(with:d)) as? [[String:Any]],case let l=a.filter({!drop.contains($0["id"] as? String ?? "")}),!l.isEmpty,let e=try? JSONSerialization.data(withJSONObject:l,options:.sortedKeys) else{return};d=e}
  guard d != old.first.flatMap({try? Data(contentsOf:$0.file)}) else{return}
  guard write(d,folder(db).appendingPathComponent("items-"+form.string(from:now)+".json")) else{return}
  let gone=Set(extra(old.map(\.date)+[now],now));for x in old where gone.contains(x.date){try? FileManager.default.removeItem(at:x.file)}
 }
 // 有几条读⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠不出来时，保留其他的
 static func read<T:Decodable>(_ d:Data,_ kind:T.Type)->(list:[T],bad:Int)?{
  if let l=try? JSONDecoder().decode([T].self,from:d){return (l,0)}
  guard let a=(try? JSONSerialization.jsonObject(with:d)) as? [Any] else{return nil}
  let l=a.compactMap{x in (try? JSONSerialization.data(withJSONObject:x,options:.fragmentsAllowed)).flatMap{try? JSONDecoder().decode(T.self,from:$0)}}
  return l.isEmpty ? nil:(l,a.count-l.count)
 }
 // 坏掉的原⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠文件最多留 3 份。连内容都读不到时整个移走
 private static func aside(_ db:URL,_ d:Data?,_ now:Date){
  let fm=FileManager.default,dir=folder(db),to=dir.appendingPathComponent("damaged-"+form.string(from:now)+".json")
  if let d{if d.isEmpty{return};_=write(d,to)}else{try? fm.createDirectory(at:dir,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700]);try? fm.moveItem(at:db,to:to)}
  for f in ((try? fm.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? []).filter({$0.lastPathComponent.hasPrefix("damaged-")}).sorted(by:{$0.path>$1.path}).dropFirst(3){try? fm.removeItem(at:f)}
 }
 // 读不出来⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的原文件先另存，绝不直接覆盖
 static func load<T:Decodable>(_ db:URL,_ kind:T.Type,_ now:Date=Date())->(list:[T],from:Origin){
  guard FileManager.default.fileExists(atPath:db.path) else{
   for b in all(db){if let d=try? Data(contentsOf:b.file),let r=read(d,kind){return (r.list,.backup(b.date))}}
   return ([],.none)
  }
  let d=try? Data(contentsOf:db)
  if let d,let r=read(d,kind){
   if r.bad==0{return (r.list,.normal)}
   aside(db,d,now);return (r.list,.partial(r.bad))
  }
  aside(db,d,now)
  for b in all(db){if let d=try? Data(contentsOf:b.file),let r=read(d,kind){return (r.list,.backup(b.date))}}
  return ([],.lost)
 }
 static func clear(_ db:URL){try? FileManager.default.removeItem(at:folder(db))}
}
// 硬盘：文⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠件所在的卷、剩余空间、有没有被拔掉
enum Disk{
 // 还不存在⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的文件夹看上一层
 static func volume(_ u:URL)->String?{
  var p=u.standardizedFileURL.path,s=statfs()
  while statfs(p,&s) != 0{let up=(p as NSString).deletingLastPathComponent;if up==p || up.isEmpty{return nil};p=up}
  return withUnsafeBytes(of:s.f_mntonname){String(cString:$0.bindMemory(to:CChar.self).baseAddress!)}
 }
 // 系统能腾⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠出来的空间也算上。外接硬盘上那一项可能是 0，所以取大的
 static func free(_ volume:String)->Int64?{
  let v=try? URL(fileURLWithPath:volume).resourceValues(forKeys:[.volumeAvailableCapacityKey,.volumeAvailableCapacityForImportantUsageKey])
  guard let a=v?.volumeAvailableCapacity else{return nil};return max(Int64(a),v?.volumeAvailableCapacityForImportantUsage ?? 0)
 }
 // /Vol⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠umes 下的硬盘不在了，返回它的名字
 static func missing(_ u:URL)->String?{
  let c=u.pathComponents;guard c.count>2,c[1]=="Volumes" else{return nil}
  let root="/Volumes/"+c[2];var l=stat();guard lstat(root,&l)==0 else{return c[2]}
  if l.st_mode & S_IFMT==S_IFLNK{return nil}
  return volume(URL(fileURLWithPath:root))==root ? nil:c[2]
 }
 // 已经占用⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠的空间：有的硬盘会预先占满整个文件
 static func used(_ dir:URL)->Int64{
  ((try? FileManager.default.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? []).reduce(0){var s=stat();return lstat($1.path,&s)==0 ? $0+Int64(s.st_blocks)*512:$0}
 }
 // 每个卷还⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠差多少。wants 是每个任务在各个卷上还要写的字节
 static func short(_ wants:[String:Int64],_ room:(String)->Int64?,spare:Int64=100_000_000)->Int64{
  wants.compactMap{v,n in n>0 ? room(v).map{n+spare-$0}:nil}.max().map{max(0,$0)} ?? 0
 }
}
// 指定“某⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠天某时”显示用
enum Moment{
 static func text(_ d:Date,_ now:Date=Date())->String{
  let f=DateFormatter();f.locale=Locale(identifier:"en_US_POSIX");f.dateFormat=Calendar.current.isDate(d,inSameDayAs:now) ? "HH:mm":Calendar.current.component(.year,from:d)==Calendar.current.component(.year,from:now) ? "MM-dd HH:mm":"yyyy-MM-dd HH:mm";return f.string(from:d)
 }
}
