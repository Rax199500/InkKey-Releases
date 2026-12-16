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
 func name(_ key:String)->String { Typing3.profileKey(UserDefaults.standard.integer(forKey:"profile"),key) }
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
