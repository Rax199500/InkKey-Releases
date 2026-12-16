import UIKit
import PencilKit
final class InkPanel: UIView {
 let paper = PKCanvasView()
 let label = UILabel()
 let saved = "savedInkSignature"
 let copyEnabled: Bool
 init(full: Bool, close: @escaping () -> Void) {
  copyEnabled = full
  super.init(frame:.zero)
  let stack = UIStackView()
  stack.axis = .vertical
  stack.spacing = 4
  stack.translatesAutoresizingMaskIntoConstraints = false
  addSubview(stack)
  NSLayoutConstraint.activate([stack.leftAnchor.constraint(equalTo:leftAnchor),stack.rightAnchor.constraint(equalTo:rightAnchor),stack.topAnchor.constraint(equalTo:topAnchor),stack.bottomAnchor.constraint(equalTo:bottomAnchor)])
  label.textAlignment = .center
  label.font = .systemFont(ofSize:13,weight:.medium)
  label.adjustsFontSizeToFitWidth = true
  label.textColor = .white
  label.backgroundColor = .systemIndigo
  label.text = "Ink • توقيعك    Draw here or load a signature"
  stack.addArrangedSubview(label)
  label.heightAnchor.constraint(equalToConstant:26).isActive = true
  paper.overrideUserInterfaceStyle = .light
  paper.backgroundColor = .white
  paper.drawingPolicy = .anyInput
  paper.isScrollEnabled = false
  paper.tool = PKInkingTool(.pen,color:.black,width:4)
  stack.addArrangedSubview(paper)
  let bar = UIStackView()
  bar.distribution = .fillEqually
  bar.spacing = 3
  stack.addArrangedSubview(bar)
  bar.heightAnchor.constraint(equalToConstant:40).isActive = true
  for title in ["Back","Clear","Save","Load","Delete","Copy"] {
   let b = UIButton(type:.system)
   b.backgroundColor = .systemIndigo
   b.layer.cornerRadius = 7
   b.setTitleColor(.white,for:.normal)
   b.setTitle(title,for:.normal)
   b.titleLabel?.adjustsFontSizeToFitWidth = true
   b.addAction(UIAction { [weak self] _ in
    if title == "Back" { close() } else { self?.act(title) }
   },for:.touchUpInside)
   bar.addArrangedSubview(b)
  }
 }
 required init?(coder:NSCoder){fatalError()}
 var pending = ""
 func act(_ title:String){
  let defaults = UserDefaults.standard
  let confirmed = pending == title
  pending = ""
  switch title {
  case "Clear": paper.drawing = PKDrawing(); label.text = "Canvas cleared"
  case "Delete":
   if !confirmed { pending = title; label.text = "Tap Delete again to erase the saved signature"; return }
   defaults.removeObject(forKey:saved);paper.drawing = PKDrawing();label.text = "Deleted"
  case "Load":
   guard let data = defaults.data(forKey:saved), var drawing = try? PKDrawing(data:data) else {label.text = "No saved signature";return}
   let rect = drawing.bounds
   let s = min(1,(paper.bounds.width-12)/max(1,rect.width),(paper.bounds.height-12)/max(1,rect.height))
   drawing.transform(using:CGAffineTransform(a:s,b:0,c:0,d:s,tx:6-rect.minX*s,ty:6-rect.minY*s))
   paper.drawing = drawing;label.text = "Signature • توقيعك"
  default:
   let drawing = paper.drawing
   guard !drawing.strokes.isEmpty else {label.text = "Draw something first";return}
   if title == "Save" {
    if defaults.data(forKey:saved) != nil && !confirmed {pending = title;label.text = "Tap Save again to replace your signature";return}
    defaults.set(drawing.dataRepresentation(),forKey:saved);label.text = "Signature saved • تم الحفظ"
   } else {
    guard copyEnabled else { label.text = "Image copy requires Allow Full Access";return }
    let bounds = drawing.bounds.insetBy(dx:-8,dy:-8)
    let image = drawing.image(from:bounds,scale:min(4,1500/max(bounds.width,bounds.height)))
    if let data = image.pngData() {
     UIPasteboard.general.setItems([["public.png":data]],options:[.localOnly:true,.expirationDate:Date().addingTimeInterval(120)])
     label.text = "Copied • Paste in a chat within 2 minutes"
    }
   }
  }
 }
}

final class LetterBook {
 let cache = NSCache<NSString,UIImage>()
 static let groups: [[String]] = [
  ["a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z"],
  ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z"],
  ["ا","ب","ت","ث","ج","ح","خ","د","ذ","ر","ز","س","ش","ص","ض","ط","ظ","ع","غ","ف","ق","ك","ل","م","ن","ه","و","ي","ى","ة","ء","ؤ","ئ","أ","إ","آ","لا","لأ","لإ","لآ"],
  ["0","1","2","3","4","5","6","7","8","9","١","٢","٣","٤","٥","٦","٧","٨","٩","٠"]
 ]
 init(){cache.countLimit = 110}
 func name(_ key:String)->String { Bridge.letter(UserDefaults.standard.integer(forKey:"profile"),key) }
 func read(_ key:String)->PKDrawing? {
  guard let data = UserDefaults.standard.data(forKey:name(key)) else{return nil}
  return try? PKDrawing(data:data)
 }
 func save(_ drawing:PKDrawing,_ key:String){
  UserDefaults.standard.set(drawing.strokes.isEmpty ? nil : drawing.dataRepresentation(),forKey:name(key))
  cache.removeObject(forKey:key as NSString)
 }
 func image(_ key:String)->UIImage? {
  if let img = cache.object(forKey:key as NSString){return img}
  guard let d = read(key), !d.strokes.isEmpty else{return nil}
  let r = d.bounds.insetBy(dx:-2,dy:-2)
  let img = d.image(from:r,scale:min(5,96/max(r.width,r.height)))
  cache.setObject(img,forKey:key as NSString)
  return img
 }
 func connected(_ images:[UIImage])->UIImage {
  let widths = images.map{min(32,max(8,22*$0.size.width/max(1,$0.size.height)))}
  let size = CGSize(width:widths.reduce(0,+)+CGFloat(images.count-1)*2,height:26)
  return UIGraphicsImageRenderer(size:size).image{ ctx in
   var x = size.width
   for (i,im) in images.enumerated(){
    let width = widths[i]
    let h = min(23,width*im.size.height/max(1,im.size.width))
    if i>0 {
     ctx.cgContext.setStrokeColor(UIColor.black.cgColor)
     ctx.cgContext.setLineWidth(1.6)
     ctx.cgContext.move(to:CGPoint(x:x+5,y:17))
     ctx.cgContext.addLine(to:CGPoint(x:x-3,y:17))
     ctx.cgContext.strokePath()
    }
    x -= width
    im.draw(in:CGRect(x:x,y:21-h,width:width,height:h))
    x -= 2
   }
  }
 }
 func render(_ value:String)->NSAttributedString {
  let out = NSMutableAttributedString(string:"")
  var s = value[...]
  while let ch = s.first {
   if "بتثجحخسشصضطظعغفقكلمنهيئ".contains(ch) {
    var rest = s
    var group = [UIImage]()
    while let c = rest.first, LetterBook.groups[2].contains(String(c)),c != "ء" {
     let pair = String(rest.prefix(2))
     let part = ["لا","لأ","لإ","لآ"].contains(pair) && image(pair) != nil ? pair:String(c)
     guard let glyph = image(part) else{break}
     group.append(glyph);rest = rest.dropFirst(part.count)
     if part.count>1 || "اأإآدذرزوؤةى".contains(c){break}
    }
    if group.count>1 {
     let line = connected(group)
     let attachment = NSTextAttachment()
     attachment.image = line
     attachment.bounds = CGRect(x:0,y:-5,width:line.size.width,height:26)
     out.append(NSAttributedString(string:"\u{200F}"))
     out.append(NSAttributedString(attachment:attachment))
     s = rest;continue
    }
   }
   var token = String(ch)
   if ch == "ل",s.count > 1 {
    let pair = String(s.prefix(2))
    if ["لا","لأ","لإ","لآ"].contains(pair),image(pair) != nil {token = pair}
   }
   s = s.dropFirst(token.count)
   if let im = image(token){
    let a = NSTextAttachment()
    a.image = im
    let sc = 24/max(im.size.width,im.size.height)
    a.bounds = CGRect(x:0,y:-4,width:im.size.width*sc,height:im.size.height*sc)
    out.append(NSAttributedString(string:(ch.unicodeScalars.first?.value ?? 0) >= 1536 ? "\u{200F}" : "\u{200E}"))
    out.append(NSAttributedString(attachment:a))
   }else{out.append(NSAttributedString(string:token,attributes:[.font:UIFont.systemFont(ofSize:21),.foregroundColor:UIColor.black]))}
  }
  return out
 }
}

final class LetterPad:UIStackView {
 let book:LetterBook
 let paper = PKCanvasView()
 let guide = UILabel()
 let modes = UISegmentedControl(items:["abc","ABC","عربي","123"])
 let position = UIButton(type:.system)
 var index = 0
 var list:[String]{LetterBook.groups[modes.selectedSegmentIndex]}
 var key:String{list[index]}
 init(_ source:LetterBook,arabic:Bool,close:@escaping ()->Void){
  book = source
  super.init(frame:.zero)
  axis = .vertical;spacing = 4
  modes.selectedSegmentIndex = arabic ? 2:0
  modes.addAction(UIAction{[weak self] _ in self?.index = 0;self?.load()},for:.valueChanged)
  addArrangedSubview(modes)
  let sheet = UIView()
  sheet.backgroundColor = .white
  sheet.clipsToBounds = true
  addArrangedSubview(sheet)
  for v in [guide as UIView,paper as UIView]{sheet.addSubview(v);v.frame = sheet.bounds;v.autoresizingMask = [.flexibleWidth,.flexibleHeight]}
  guide.font = .systemFont(ofSize:88);guide.textAlignment = .center;guide.textColor = .lightGray
  paper.overrideUserInterfaceStyle = .light;paper.drawingPolicy = .anyInput
  paper.isOpaque = false;paper.backgroundColor = .clear;paper.isScrollEnabled = false
  paper.tool = PKInkingTool(.pen,color:.black,width:4)
  let row = UIStackView();row.spacing = 3;row.distribution = .fillEqually
  row.heightAnchor.constraint(equalToConstant:40).isActive = true;addArrangedSubview(row)
  for title in ["Back","‹","Guide","Clear","Delete","Save ›"] {
   let b = title == "Guide" ? position:UIButton(type:.system)
   b.backgroundColor = .systemIndigo;b.layer.cornerRadius = 7;b.setTitleColor(.white,for:.normal)
   b.setTitle(title,for:.normal);b.titleLabel?.adjustsFontSizeToFitWidth = true
   b.addAction(UIAction{[weak self] _ in
    guard let self = self else{return}
    switch title {
    case "Back":close()
    case "Guide":self.guide.isHidden.toggle()
    case "Clear":self.paper.drawing = PKDrawing()
    case "Delete":self.book.save(PKDrawing(),self.key);self.load()
    case "‹":self.index = (self.index+self.list.count-1)%self.list.count;self.load()
    default:
     if !self.paper.drawing.strokes.isEmpty {self.book.save(self.paper.drawing,self.key)}
     self.index = (self.index+1)%self.list.count;self.load()
    }
   },for:.touchUpInside)
   row.addArrangedSubview(b)
  }
  DispatchQueue.main.async{[weak self] in self?.load()}
 }
 required init(coder:NSCoder){fatalError()}
 func load(){
  guide.text = key;position.setTitle(key+" ◉",for:.normal)
  var d = book.read(key) ?? PKDrawing()
  if !d.strokes.isEmpty {
   let r = d.bounds
   let f = min(1,max(1,paper.bounds.width-8)/max(1,r.width),max(1,paper.bounds.height-8)/max(1,r.height))
   d.transform(using:CGAffineTransform(a:f,b:0,c:0,d:f,tx:paper.bounds.midX-r.midX*f,ty:paper.bounds.midY-r.midY*f))
  }
  paper.drawing = d
 }
}

import AVFoundation
import CoreText
enum Bridge {
 static let type = "io.rax.inkkey.settings39"
 static let sounds = ["tap","glass","","pop","wood","bell","soft","switchtap",""]
 static let ranges:[String:ClosedRange<Int>] = [
 "voice":0...8,"volume":0...100,"strength":0...4,"profile":0...4,"theme":8...152,"mode":0...3,"shape":0...5,"gap":1...8,"size":14...34,"radius":0...24,"width":75...100,"board":248...410,"ball":65...100,"style":0...5,"fill":0...16777215,"fg":0...16777215,"base":0...16777215,"keyTint":0...6,"keyInk":0...6]
 static let flags = ["fast","fix","cap","glide","mute","paintKeys","paintLetters","paintBase","useInk","strip","compact","variants","usePhoto"]
 static let ids = ["enRows","arRows"]
 static let standard = [["qwertyuiop","asdfghjkl","zxcvbnm"],["ضصثقفغعهخحج","شسيبلاتنمكط","ئءؤرىةوزظدذ"]]
 static func letter(_ index:Int,_ key:String)->String{
  (index == 0 ? "" : "profile.\(index).")+"ink.letter."+key.unicodeScalars.map{String($0.value)}.joined(separator:"-")
 }
 static func url(_ key:String)->URL{
  FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("ink39-"+key)
 }
 static func audio(_ id:Int)->AVAudioPlayer? {
  guard sounds.indices.contains(id),id != 2 else{return nil}
  let url = id == 8 ? self.url("clip.caf"):Bundle.main.url(forResource:sounds[id],withExtension:"wav",subdirectory:"Clicks")
  guard let file = url else{return nil}
  return try? AVAudioPlayer(contentsOf:file)
 }
 static func font(_ size:CGFloat)->UIFont? {
  guard let provider = CGDataProvider(url:url("font") as CFURL),let face = CGFont(provider),let name = face.postScriptName else{return nil}
  CTFontManagerRegisterGraphicsFont(face,nil)
  return UIFont(name:name as String,size:size)
 }
 static func receive()->Bool{
  guard let data = UIPasteboard.general.data(forPasteboardType:type),data.count <= 12000000,
   let dict = try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:Any],dict["version"] as? Int == 39 else{return false}
  var safe = [String:Any]()
  var files = [String:Data]()
  var inkKeys = Set(["savedInkSignature"])
  for i in 0..<5 {for k in LetterBook.groups.flatMap({$0}){inkKeys.insert(letter(i,k))}}
  for (k,v) in dict {
   if let range = ranges[k],let x = v as? Int,range.contains(x){safe[k] = x}
   if flags.contains(k),let x = v as? Bool {safe[k] = x}
   if ids.contains(k),let rows = v as? [String],rows.count == 3,rows.allSatisfy({!$0.isEmpty && $0.count <= 11 && $0.allSatisfy{$0.isLetter || $0.isNumber}}){safe[k] = rows}
   if k == "rules",let map = v as? [String:String],map.count <= 100,map.allSatisfy({!$0.key.isEmpty && $0.key.count <= 32 && $0.value.count <= 256}){safe[k] = map}
   if k == "words",let x = v as? String,x.count <= 2000{safe[k] = x}
   if ["emojiIcon","langIcon"].contains(k),let x = v as? String,x.count <= 4{safe[k] = x}
   if k == "weights",let map = v as? [String:Int],map.values.allSatisfy({(65...155).contains($0)}){safe[k] = map}
   if inkKeys.contains(k),let x = v as? Data,x.isEmpty || (try? PKDrawing(data:x)) != nil {safe[k] = x}
   if ["clip.caf","font","photo"].contains(k),let x = v as? Data {files[k] = x}
  }
  guard safe.count+files.count == dict.count-1 else{return false}
  do {for (k,x) in files{try x.write(to:url(k),options:.atomic)}}catch{return false}
  let p = UserDefaults.standard
  for (k,v) in safe {
   if (v as? Data)?.isEmpty == true {p.removeObject(forKey:k)}else{p.set(v,forKey:k)}
  }
  if safe["enRows"] != nil {p.removeObject(forKey:"enKeys");p.removeObject(forKey:"arKeys")}
  return true
 }
}
enum Catalog {
 static let english = ["iOS light","iOS dark","Lilac","Custom","Block world • grass","Block world • diamond","Arcade neon","Racing red","Pixel sunset","Rose garden","Cherry blossom","Bubblegum","Ocean","Football pitch","Cinema gold","Space opera","Detective noir","Superhero","Galaxy","Amber","Mint","Ice blue","Cotton candy","Blackout","Lavender sky","Desert dusk","Royal blue","Cyber lime","Coral reef","Cloud white","Neon aqua","Laser rose","Volt","Ultraviolet","Hot lava","Ion blue","Honey oak","Walnut","Birch","Rosewood","Bamboo","Ebony","Titanium","Champagne","Rose gold","Dark steel","Copper","Glacier","Pine forest","Deep sea","Sand dunes","Northern lights","Lotus","Volcanic ash","Peach milk","Pistachio","Blueberry","Lemon cream","Candy floss","Sea glass","Retro console","Cyber sunset","Circuit board","Carbon red","Midnight arcade","Purple storm","Iris","Ember","Tide","Lagoon","Berry","Slate","Tide • Lagoon","Tide • Rose","Tide • Sunset","Tide • Iris","Tide • Mint","Tide • Frost","Neon ribbons • Lagoon","Neon ribbons • Rose","Neon ribbons • Sunset","Neon ribbons • Iris","Neon ribbons • Mint","Neon ribbons • Frost","Retro grid • Lagoon","Retro grid • Rose","Retro grid • Sunset","Retro grid • Iris","Retro grid • Mint","Retro grid • Frost","Aurora • Lagoon","Aurora • Rose","Aurora • Sunset","Aurora • Iris","Aurora • Mint","Aurora • Frost","Snow • Lagoon","Snow • Rose","Snow • Sunset","Snow • Iris","Snow • Mint","Snow • Frost","Rain • Lagoon","Rain • Rose","Rain • Sunset","Rain • Iris","Rain • Mint","Rain • Frost","Bubbles • Lagoon","Bubbles • Rose","Bubbles • Sunset","Bubbles • Iris","Bubbles • Mint","Bubbles • Frost","Petals • Lagoon","Petals • Rose","Petals • Sunset","Petals • Iris","Petals • Mint","Petals • Frost","Stars • Lagoon","Stars • Rose","Stars • Sunset","Stars • Iris","Stars • Mint","Stars • Frost","Pixels • Lagoon","Pixels • Rose","Pixels • Sunset","Pixels • Iris","Pixels • Mint","Pixels • Frost","Orbit • Lagoon","Orbit • Rose","Orbit • Sunset","Orbit • Iris","Orbit • Mint","Orbit • Frost","Ripples • Lagoon","Ripples • Rose","Ripples • Sunset","Ripples • Iris","Ripples • Mint","Ripples • Frost"]
 static let arabic = ["آيفون فاتح","آيفون داكن","ليلكي","مخصص","عالم المكعبات • عشب","عالم المكعبات • ألماس","نيون الألعاب","أحمر السباق","غروب البكسل","حديقة الورود","زهر الكرز","علكة وردية","المحيط","ملعب كرة القدم","ذهب السينما","الفضاء","المحقق","البطل الخارق","المجرة","الكهرمان","النعناع","أزرق جليدي","غزل البنات","أسود","سماء بنفسجية","غروب الصحراء","أزرق ملكي","أخضر ساطع","شعاب مرجانية","أبيض سحابي","نيون مائي","وردي ليزر","فولت","بنفسجي مضيء","حمم نارية","أزرق كهربائي","بلوط عسلي","جوز","بتولا","خشب الورد","خيزران","أبنوس","تيتانيوم","ذهبي فاتح","ذهب وردي","فولاذ داكن","نحاس","جليد","غابة الصنوبر","أعماق البحر","كثبان رملية","الشفق القطبي","اللوتس","رماد بركاني","حليب الخوخ","فستق","توت أزرق","كريمة الليمون","غزل وردي","زجاج البحر","ألعاب كلاسيكية","غروب رقمي","لوحة إلكترونية","كربون أحمر","ألعاب منتصف الليل","عاصفة بنفسجية","سوسن","جمرة","مدّ","بحيرة","توت","صخر","أمواج • البحيرة","أمواج • الورد","أمواج • الغروب","أمواج • البنفسج","أمواج • النعناع","أمواج • الجليد","شرائط نيون • البحيرة","شرائط نيون • الورد","شرائط نيون • الغروب","شرائط نيون • البنفسج","شرائط نيون • النعناع","شرائط نيون • الجليد","شبكة • البحيرة","شبكة • الورد","شبكة • الغروب","شبكة • البنفسج","شبكة • النعناع","شبكة • الجليد","شفق • البحيرة","شفق • الورد","شفق • الغروب","شفق • البنفسج","شفق • النعناع","شفق • الجليد","ثلج • البحيرة","ثلج • الورد","ثلج • الغروب","ثلج • البنفسج","ثلج • النعناع","ثلج • الجليد","مطر • البحيرة","مطر • الورد","مطر • الغروب","مطر • البنفسج","مطر • النعناع","مطر • الجليد","فقاعات • البحيرة","فقاعات • الورد","فقاعات • الغروب","فقاعات • البنفسج","فقاعات • النعناع","فقاعات • الجليد","بتلات • البحيرة","بتلات • الورد","بتلات • الغروب","بتلات • البنفسج","بتلات • النعناع","بتلات • الجليد","نجوم • البحيرة","نجوم • الورد","نجوم • الغروب","نجوم • البنفسج","نجوم • النعناع","نجوم • الجليد","بكسلات • البحيرة","بكسلات • الورد","بكسلات • الغروب","بكسلات • البنفسج","بكسلات • النعناع","بكسلات • الجليد","مدارات • البحيرة","مدارات • الورد","مدارات • الغروب","مدارات • البنفسج","مدارات • النعناع","مدارات • الجليد","تموجات • البحيرة","تموجات • الورد","تموجات • الغروب","تموجات • البنفسج","تموجات • النعناع","تموجات • الجليد"]
 static let codes = ["D1D5DB D1D5DB FFFFFF ADB4BF","353539 252529 606064 48484C","DFD6FF B7A0F3 FBF7FF C7B8EE","ABDeda ABDEDA FFFFFF AABDCF","60AB42 704427 F1FFD5 ABD37B","175658 13202A 87F9E3 4DBDBE","110F31 502067 37295B 7734A1","15161A 900C19 393B43 B61723","FFAD68 8A3777 FFE9D4 FFB579","F886A8 973562 FFE8ED FFBECE","FFDCE7 EBA5C5 FFF8FB F0B7CD","A163E3 F779BA FFF0FA E0BCFF","054165 0786A2 0F537F 126790","177346 11432F F5FFF9 A0E2AF","171310 644513 FFE7A4 EAC16C","060818 26216B 262951 49458E","171717 484848 292929 555555","133088 9F192A FFF5CD FFB862","140F38 572473 402A70 673282","974211 FFAD27 FFF5C7 FFD081","88D4B9 C1F6E6 F4FFFE 9CD9CE","A0CCEF EBF7FF FFFFFF B9D9F5","FAA5CA 95DFFF FFF6FF D0C1FF","000000 000000 222222 333333","A78CDF C5DAFF FBF9FF C8BCEB","763C64 E88949 FFEDCD F0BB97","0E1C65 3462BD 203B8D 5260AD","091B11 304121 C8FF64 95D44F","027779 EF8176 FFF0E2 FFBFA6","F4F6FC DDE1E9 FFFFFF CDD3E0","00131D 003744 05202C 09405C","1C0018 480036 290D28 530C42","101900 293D00 161D0D 2A4318","110632 401272 201239 381D64","180501 591B07 250D06 572110","010F28 062960 051733 0F3261","A25A26 643015 FFD293 EBAA66","603621 2B160F 60351F 462213","DDC59E A38666 FFEACE E2C398","733035 311015 772F38 4E1823","8A8A45 414221 E9E3AD B7C376","352923 171210 473B35 231C18","5A687E 192330 D0D9E6 95A9C1","715635 C99852 F9DFB5 D5AB6D","9D6964 563235 F9CABD E59C8F","434957 090C14 323B4D 1A1E2B","90452C 4C2414 FFB690 E79871","75C1DA 28647D D4F9FF 9BDDF5","23644A 08271F 174832 27664F","065B80 03112F 083854 105579","D68946 8F3917 FFE4AB FCB66E","171746 147B73 122A43 17525B","AD4064 672944 FFDFE4 FFABC1","49414D 18121B 352F3D 553F4B","FFCAA8 F69E9D FFF1DE FFD2BA","CCDF96 85B394 F6FFE1 D8EDB2","A8BDF6 7560B1 F1EEFF BFC9FF","FFE173 F7B675 FFF9D8 FFE59E","F69FCE CB8AC7 FFE3F6 F6B7E9","97EADA 81BAE2 E4FFFD A9E8E7","5B576F 312D46 E1DDF1 A69ACC","FF396A 381063 2B103C 6A1A52","195D45 052317 0F3027 1D5441","321317 08080D 251E25 9B1D34","050828 122887 10184C 512DA3","4F1881 0F0624 291448 6335A3","35216D 9251C6 10172C 262844","762947 D96C49 10172C 262844","13365D 197A98 10172C 262844","133E3B 21806F 10172C 262844","53274F AA4979 10172C 262844","1C2538 495B76 10172C 262844","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E","03132E 07547D 11152E 17122E","250B2D 89174C 11152E 17122E","250D22 943318 11152E 17122E","0D0934 4C2390 11152E 17122E","001C25 00654C 11152E 17122E","08132C 2258A0 11152E 17122E"]
 static func rgb(_ x:Int)->UIColor {
  UIColor(red:CGFloat(x >> 16)/255,green:CGFloat((x >> 8)&255)/255,blue:CGFloat(x&255)/255,alpha:1)
 }
 static let colors:[[UIColor]] = codes.map { line in
  line.split(separator:" ").map { rgb(Int($0,radix:16) ?? 0) }
 }
 static func accent(_ n:Int)->UIColor {
  let neon = [0x40fff2,0xff79dc,0xc9ff40,0xdcb2ff,0xff9057,0x72c9ff]
  let live = [0x45fafc,0xff98cb,0xffcf60,0xce9aff,0x84ffbf,0xbdeaff]
  if n >= 72 {return rgb(live[n%6])}
  return (30...35).contains(n) ? rgb(neon[n%6]):.white
 }
 static func text(_ c:UIColor)->UIColor {
  var r:CGFloat = 0,g:CGFloat = 0,b:CGFloat = 0,a:CGFloat = 0
  c.getRed(&r,green:&g,blue:&b,alpha:&a)
  return r*0.299 + g*0.587 + b*0.114 > 0.56 ? .black:.white
 }
 static func paint(_ n:Int,_ rect:CGRect){
  let w = rect.width,h = rect.height
  guard w > 1,h > 1 else{return}
  let p = colors[n]
  let gradient = CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(),colors:[p[0].cgColor,p[1].cgColor] as CFArray,locations:nil)!
  UIGraphicsGetCurrentContext()?.drawLinearGradient(gradient,start:.zero,end:CGPoint(x:0,y:h),options:[])
  if n < 4 || (19...29).contains(n){return}
  let style = n >= 72 ? (n-72)/6 : -1
  let path = UIBezierPath()
  let step = w/24
  path.lineWidth = max(0.6,step*0.09)
  func line(_ x:CGFloat,_ y:CGFloat,_ a:CGFloat,_ b:CGFloat){
   path.move(to:CGPoint(x:x,y:y));path.addLine(to:CGPoint(x:a,y:b))
  }
  if n == 4 || n == 5 {
   let s = w/38
   for x in 0..<38 {for y in 0..<Int(ceil(h/s)){
    let k = (x*97+y*73+x*y*13)%17
    let grass = y < 3+k%3
    let base = n == 4 ? (grass ? 0x65a645:0x775034):(k<4 ? 0x42e0d4:0x315659)
    rgb(base).withAlphaComponent(0.5+CGFloat(k)/34).setFill()
    UIRectFillUsingBlendMode(CGRect(x:CGFloat(x)*s,y:CGFloat(y)*s,width:s+0.2,height:s+0.2),.normal)
   }}
   return
  }
  if n == 13 {
   line(w/2,0,w/2,h);path.append(UIBezierPath(ovalIn:rect.insetBy(dx:w/2-h/4,dy:h/4)))
  } else if n == 14 {
   for x in stride(from:CGFloat(0),to:w,by:step*2){line(x,2,x+step,2);line(x,h-2,x+step,h-2)}
   path.lineWidth = 4
  } else if (30...35).contains(n) || style == 2 {
   for i in 0...24 {let x = CGFloat(i)*step;line(style == 2 ? w/2:x,0,x,h)}
   for j in 0...12 {let y = CGFloat(j)*h/12;line(0,y,w,y)}
  } else if (36...41).contains(n) || (48...53).contains(n) || [0,1,3].contains(style) {
   let grain = n >= 36 && n < 42
   for j in 0...32 {
    let y = CGFloat(j)*h/32
    let d = grain ? CGFloat(j%5)*step/3:h*0.22
    path.move(to:CGPoint(x:0,y:y))
    path.addCurve(to:CGPoint(x:w,y:y),controlPoint1:CGPoint(x:w*0.25,y:y-d),controlPoint2:CGPoint(x:w*0.75,y:y+d))
   }
   if style == 1 {path.lineWidth = 2;path.setLineDash([12,5],count:2,phase:0)}
   if style == 3 {path.lineWidth = 4;path.apply(CGAffineTransform(a:1,b:0.32,c:0,d:1,tx:0,ty:-w*0.16))}
  } else if [6,7,17].contains(n) || (42...47).contains(n) || (60...71).contains(n) {
   for x in stride(from:-h,to:w,by:step){line(x,0,x+h,h)}
  } else {
   for i in 0..<100 {
    let x = CGFloat((i*67+11)%101)*w/101
    let y = CGFloat((i*i*3+i*23)%103)*h/103
    let d = step*CGFloat(i%4+1)/6
    let box = CGRect(x:x,y:y,width:d,height:d)
    switch style {
    case 5:line(x,y,x-step/3,y+step)
    case 7:path.append(UIBezierPath(ovalIn:CGRect(x:x,y:y,width:d,height:2*d)))
    case 8:line(x-d,y,x+d,y);line(x,y-d,x,y+d)
    case 9:path.append(UIBezierPath(rect:box))
    case 10,11:
     if i<9 {
      let r = CGFloat(i+1)*step
      let ry = style == 10 ? r/3:r
      path.append(UIBezierPath(ovalIn:CGRect(x:w/2-r,y:h/2-ry,width:r*2,height:ry*2)))
     }
    default:path.append(UIBezierPath(ovalIn:style == 6 ? box.insetBy(dx:-d,dy:-d):box))
    }
   }
  }
  let color = accent(n).withAlphaComponent(n >= 72 ? 0.55:0.22)
  color.setStroke();color.setFill()
  if [4,7,9].contains(style){path.fill()}else{path.stroke()}
 }
}

extension Bridge {
 static func round(_ shape:Int,_ radius:Int)->CGFloat{
  [CGFloat(radius),0,11,22,15,22][shape]
 }
 static func face(_ style:Int,_ size:CGFloat)->UIFont{
  switch style {
  case 1:return .boldSystemFont(ofSize:size)
  case 2:return .italicSystemFont(ofSize:size)
  case 3:
   let d = UIFont.systemFont(ofSize:size).fontDescriptor
   return UIFont(descriptor:d.withDesign(.rounded) ?? d,size:size)
  case 4:return .monospacedSystemFont(ofSize:size,weight:.regular)
  case 5:return font(size) ?? .systemFont(ofSize:size)
  default:return .systemFont(ofSize:size)
  }
 }
}
extension Catalog {
 static func sample(_ n:Int)->UIImage{
  let fmt = UIGraphicsImageRendererFormat();fmt.scale = 1
  return UIGraphicsImageRenderer(size:CGSize(width:240,height:108),format:fmt).image{_ in
   paint(n,CGRect(x:0,y:0,width:240,height:108))
   for j in 0..<3{for i in 0..<10{
    let box = CGRect(x:6+i*23,y:7+j*32,width:20,height:27)
    colors[n][i == 0 || i == 9 ? 3:2].setFill()
    let path = UIBezierPath(roundedRect:box,cornerRadius:4)
    path.fill();accent(n).withAlphaComponent(0.6).setStroke();path.stroke()
   }}
  }
 }
}
