import UIKit
import AudioToolbox
import AVFoundation
final class Keys: UIInputViewController {
 var panel = false, editor = "", buffer = ""
 var lastWidth:CGFloat = -1
 var lettersByKey = [Character:UIButton]()
 var trace = [CGPoint]()
 let trail = CAShapeLayer()
 var swapKey = ""
 var rearranging = false
 var sizing:NSLayoutConstraint?
 let book = LetterBook()
 let preview = UILabel()
 var recent = ""
 func update(_ addition:String){
  recent = String((recent + addition).suffix(32))
  preview.textAlignment = ar ? .right:.left
  preview.attributedText = book.render(recent)
 }
 override func selectionDidChange(_ textInput:UITextInput?){
  super.selectionDidChange(textInput)
  if editor.isEmpty && textDocumentProxy.selectedText != nil {recent = "";update("")}
 }
 let wallpaper = CALayer()
 var painted = -1
 var currentDesign = 0
 var paintedSize = CGSize.zero
 func refreshPaper(){
  let n = currentDesign
  let size = view.bounds.size
  guard size.width > 1,size.height > 1,painted != n || size != paintedSize else{return}
  painted = n;paintedSize = size
  let motion = n >= 72 && !UIAccessibility.isReduceMotionEnabled
  let frame = view.bounds.insetBy(dx:motion ? -24:0,dy:motion ? -24:0)
  let format = UIGraphicsImageRendererFormat()
  format.scale = 1;format.opaque = true
  let image = UIGraphicsImageRenderer(size:frame.size,format:format).image{ _ in
   Catalog.paint(n,CGRect(origin:.zero,size:frame.size))
  }
  CATransaction.begin();CATransaction.setDisableActions(true)
  wallpaper.removeAllAnimations();wallpaper.frame = frame;wallpaper.contents = image.cgImage
  if motion {
   let style = (n-72)/6
   let axis = [0,1,3,7].contains(style) ? "x":"y"
   let anim = CABasicAnimation(keyPath:style >= 10 ? "transform.scale":"transform.translation."+axis)
   anim.fromValue = style >= 10 ? 1.0:-22.0
   anim.toValue = style >= 10 ? 1.15:22.0
   anim.duration = style == 5 ? 1.2:3.5
   anim.autoreverses = true;anim.repeatCount = .infinity
   wallpaper.add(anim,forKey:"drift")
  }
  CATransaction.commit()
 }
 override func traitCollectionDidChange(_ previous:UITraitCollection?){
  super.traitCollectionDidChange(previous)
  if isViewLoaded && !panel && previous?.userInterfaceStyle != traitCollection.userInterfaceStyle {drawKeys()}
 }
 override func viewDidLayoutSubviews(){
  super.viewDidLayoutSubviews()
  if !panel && abs(lastWidth-view.bounds.width)>1 {drawKeys()}
  refreshPaper()
 }
 var sound: AVAudioPlayer?
 var eastern = false
 let stack = UIStackView()
 var emoji = false
 var ar = false, shift = false, num = false
 let prefs = UserDefaults.standard
 override func viewDidLoad(){
 super.viewDidLoad()
 view.layer.insertSublayer(wallpaper,at:0)
 stack.axis = .vertical
 stack.spacing = 5
 stack.distribution = .fillEqually
 stack.translatesAutoresizingMaskIntoConstraints = false
 view.addSubview(stack)
 NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:3),stack.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-3),stack.topAnchor.constraint(equalTo:view.topAnchor,constant:5),stack.bottomAnchor.constraint(equalTo:view.bottomAnchor,constant:-5)])
 let h = view.heightAnchor.constraint(equalToConstant:308)
 sizing = h
 h.priority = .defaultHigh
 h.isActive = true
 if let url = Bundle.main.url(forResource:"glass",withExtension:"wav"){
  sound = try? AVAudioPlayer(contentsOf:url);sound?.prepareToPlay()
 }
 prefs.register(defaults:["fast":true,"height":1,"theme":8])
 drawKeys()
 }
 override func viewDidDisappear(_ animated: Bool){super.viewDidDisappear(animated);recent = "";editor = "";buffer = "";swapKey = "";rearranging = false;drawKeys()}
 func drawKeys(){
 panel = false
 lastWidth = view.bounds.width
 lettersByKey.removeAll()
 trail.removeFromSuperlayer()
 let mode = Typing3.layout(editor.isEmpty ? prefs.integer(forKey:"mode"):0,lastWidth)
 stack.isLayoutMarginsRelativeArrangement = true
 stack.insetsLayoutMarginsFromSafeArea = false
 stack.layoutMargins = UIEdgeInsets(top:0,left:mode.left,bottom:0,right:mode.right)
 stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
 sizing?.constant = [268,308,358][prefs.integer(forKey:"height")]
 let chosen = prefs.integer(forKey:"theme")
 let theme = chosen == 8 ? (textDocumentProxy.keyboardAppearance == .dark || (textDocumentProxy.keyboardAppearance != .light && traitCollection.userInterfaceStyle == .dark) ? 1:0):chosen
 let legacy = [0,1,66,67,68,69,70,71]
 currentDesign = legacy.indices.contains(theme) ? legacy[theme]:max(0,min(143,theme-9))
 refreshPaper()
 let surface = Catalog.colors[currentDesign]
 stack.semanticContentAttribute = .forceLeftToRight
 view.backgroundColor = surface[0]
 let letters = emoji ? ["😀😆😂🤣🥹😍😎🥳","😭🤔😅🙃😇🥰😜😄","👍👋👏🙏💪🤝🤩🔥","🎮✨⚽🏆🌸💜💙⌫"] : num ? [eastern ? "١٢٣٤٥٦٧٨٩٠":"1234567890","@#$%&*-+()","!?.,:/_=⌫"] : ar ? ["ضصثقفغعهخحج","شسيبلاتنمكط","ئءؤرىةوزظدذ","أإآؤة،؟⌫"] : ["qwertyuiop","asdfghjkl","⇧zxcvbnm⌫"]
 preview.textColor = .black;preview.backgroundColor = .white
 preview.layer.cornerRadius = 6;preview.clipsToBounds = true
 preview.lineBreakMode = .byTruncatingHead
 stack.addArrangedSubview(preview);update("")
 var rows = [["Draw","Ink","Theme",prefs.bool(forKey:"fast") ? "Fast":"Tap",prefs.bool(forKey:"mute") ? "Muted":"Sound","⚙"]]
 if !editor.isEmpty {
  preview.attributedText = nil
  preview.textColor = .black
  preview.text = buffer.isEmpty ? hint : buffer
  rows = [["Cancel","Clear","Save"]]
 }
 if rearranging {rows = [["Done","Reset",swapKey.isEmpty ? "Pick key":"Swap "+swapKey]]}
 let order = prefs.dictionary(forKey:ar ? "arKeys":"enKeys") as? [String:String] ?? [:]
 rows += letters.map{$0.map{ c in
  let key = String(c)
  return !num && !emoji && editor.isEmpty ? order[key] ?? key:key
 }}
 if ar && !emoji && !num { rows[4].insert(contentsOf:["لا","لأ","لإ","لآ"],at:3) }
 if num && !emoji { rows[3].insert(eastern ? "012":"٠١٢",at:0) }
 rows.append(["🌐",emoji ? "Back":"😊",num ? "ABC":"123",ar ? "EN":"ع","Space",".","↵"])
 for keys in rows {
 let row = UIStackView()
 row.semanticContentAttribute = .forceLeftToRight
 row.spacing = 4
 row.distribution = keys.first == "🌐" ? .fill:.fillEqually
 stack.addArrangedSubview(row)
 for (i,key) in keys.enumerated() {
 if mode.split && keys != rows[0] && i == keys.count/2 {
  let gap = UIView()
  row.addArrangedSubview(gap)
  if keys.first == "🌐" {gap.widthAnchor.constraint(equalTo:row.widthAnchor,multiplier:0.20).isActive = true}
  else {row.addArrangedSubview(UIView())}
 }
 let b = UIButton(type:.system)
 let special = keys == rows[0] || keys.first == "🌐" || key == "⌫" || key == "⇧"
 let face = surface[special ? 3:2]
 b.backgroundColor = face
 b.setTitleColor(Catalog.text(face),for:.normal)
 if currentDesign >= 72 || (30...35).contains(currentDesign){
  b.layer.borderWidth = 1;b.layer.borderColor = Catalog.accent(currentDesign).cgColor
 }
 let palette:[UIColor] = [.clear,.systemIndigo,.systemTeal,.systemPink,.systemOrange,.black,.white]
 let tint = prefs.integer(forKey:"keyTint"), ink = prefs.integer(forKey:"keyInk")
 if tint>0 {b.backgroundColor = palette[tint];b.setTitleColor(tint == 6 || tint == 2 || tint == 4 ? .black:.white,for:.normal)}
 if ink>0 {b.setTitleColor(palette[ink],for:.normal)}
 b.layer.cornerRadius = [5,0,15][prefs.integer(forKey:"shape")]
 b.titleLabel?.adjustsFontSizeToFitWidth = true
 b.setTitle(shift && key.count == 1 ? key.uppercased():key,for:.normal)
 if key == "🌐" { b.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents) }
 else {
 let glide = !rearranging && editor.isEmpty && !num && !emoji && keys.first != "🌐" && key.count == 1 && key.first?.isLetter == true && prefs.bool(forKey:"glide")
 if glide,let c = key.first {
  lettersByKey[c] = b
  b.addGestureRecognizer(UIPanGestureRecognizer(target:self,action:#selector(gliding(_:))))
 }
 let fast = !rearranging && !glide && prefs.bool(forKey:"fast") && (key.count == 1 || ["Space","لا","لأ","لإ","لآ"].contains(key)) && !["⇧","😊"].contains(key) && !(keys.first == "🌐" && key == "ع")
 b.addAction(UIAction { [weak self] _ in self?.press(key,keySwitch:keys.first == "🌐") },for:fast ? .touchDown:.touchUpInside) }
 row.addArrangedSubview(b)
 if keys.first == "🌐",let first = row.arrangedSubviews.first,first !== b {
  b.widthAnchor.constraint(equalTo:first.widthAnchor,multiplier:key == "Space" ? 2.7:(key == "↵" ? 1.9:1)).isActive = true
 }
 }
 }
 }
 func press(_ k:String, keySwitch:Bool){
 if rearranging {
  let id = ar ? "arKeys":"enKeys"
  if k == "Done" {rearranging = false;swapKey = ""}
  else if k == "Reset" {prefs.removeObject(forKey:id);swapKey = ""}
  else if !keySwitch && k.count == 1 && k.first?.isLetter == true {
   if swapKey.isEmpty {swapKey = k}
   else {
    var map = prefs.dictionary(forKey:id) as? [String:String] ?? [:]
    let a = map.first(where:{$0.value == swapKey})?.key ?? swapKey
    let b = map.first(where:{$0.value == k})?.key ?? k
    map[a] = k;map[b] = swapKey;prefs.set(map,forKey:id);swapKey = ""
   }
  }
  drawKeys();return
 }
 if !prefs.bool(forKey:"mute"){playClick()}
 vibrate()
 if !editor.isEmpty && !["⇧","ABC","123","😊","Back","012","٠١٢"].contains(k) && !(keySwitch && ["EN","ع"].contains(k)) {
  switch k {
  case "Save","↵": saveEdit();return
  case "Cancel": finishEdit();return
  case "Clear": buffer = ""
  case "⌫": buffer = String(buffer.dropLast())
  case "Space": buffer += " "
  default: buffer += shift ? k.uppercased():k
  }
  buffer = String(buffer.prefix(editor == "words" ? 2000:editor == "name" ? 22:256))
  preview.text = buffer.isEmpty ? hint:buffer
  if shift {shift = false;drawKeys()}
  return
 }
 let proxy = textDocumentProxy
 switch k {
 case "Fast","Tap":prefs.set(!prefs.bool(forKey:"fast"),forKey:"fast")
 case "⚙": tools();return
 case "Draw":
 panel = true;stack.layoutMargins = .zero
 stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
 let pad = LetterPad(book,arabic:ar){[weak self] in self?.drawKeys()}
 stack.addArrangedSubview(pad)
 let globe = UIButton(type:.system);globe.setTitle("🌐",for:.normal)
 globe.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents)
 pad.addSubview(globe);globe.frame = CGRect(x:0,y:36,width:36,height:36)
 return
 case "Muted","Sound": prefs.set(!prefs.bool(forKey:"mute"),forKey:"mute")
 case "Back","😊": emoji.toggle(); shift = false
 case "Ink":
 panel = true;stack.layoutMargins = .zero
 stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
 let inkPanel = InkPanel(full:hasFullAccess){ [weak self] in self?.drawKeys() }
 stack.addArrangedSubview(inkPanel)
 let globe = UIButton(type:.system)
 globe.setTitle("🌐",for:.normal)
 globe.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents)
 inkPanel.addSubview(globe);globe.frame = CGRect(x:0,y:0,width:32,height:26)
 return
 case "012","٠١٢": eastern.toggle()
 case "Theme": appearance();return
 case "Fix","Fix ✓","Caps","Caps ✓":
 let id = k.hasPrefix("Fix") ? "fix":"cap"
 prefs.set(!prefs.bool(forKey:id),forKey:id)
 case "EN" where keySwitch, "ع" where keySwitch: ar.toggle(); shift = false; num = false; emoji = false
 case "ABC","123": num.toggle(); emoji = false; shift = false
 case "⇧": shift.toggle()
 case "⌫": proxy.deleteBackward();recent = String(recent.dropLast());update("");return
 case "↵": proxy.insertText("\n");recent = "";update("");return
 case "Space":
 let shortcuts = rules
 if !shortcuts.isEmpty,proxy.selectedText?.isEmpty != false,let (count,text) = Typing3.expansion(recent,proxy.documentContextBeforeInput,shortcuts){
  for _ in 0..<count {proxy.deleteBackward()}
  proxy.insertText(text+" ");recent = String(recent.dropLast(count));update(text+" ");return
 }
 let before = prefs.bool(forKey:"fix") ? (proxy.documentContextBeforeInput ?? "") : ""
 if prefs.bool(forKey:"fix") && (before == "teh" || before.hasSuffix(" teh")) {
 for _ in 0..<3 { proxy.deleteBackward() }
 proxy.insertText("the");recent = String(recent.dropLast(3))+"the"
 }
 proxy.insertText(" ");update(" ");return
 default:
 let before = prefs.bool(forKey:"cap") ? (proxy.documentContextBeforeInput ?? "") : ""
 let cap = prefs.bool(forKey:"cap") && (before.isEmpty || before.hasSuffix(". "))
 let output = shift ? k.uppercased() : cap ? k.prefix(1).uppercased()+String(k.dropFirst()):k
 proxy.insertText(output);update(output)
 if !shift { return }
 shift = false
 }
 drawKeys()
 }
}
import Foundation
enum Typing3 {
 static let bank = "hello hi hey yes no ok okay great nice thanks thank you welcome good morning afternoon evening night bye goodbye day today tomorrow yesterday happy birthday love like cool awesome amazing please sorry fine how are we they she he it is my your name where what when why who which will can help me this that here there the for and or not with from was have had want need some any all about now later soon at to on in of up down go going come get call send see meet home school work play game music football family friend friends mom dad brother sister food water coffee tea dinner lunch time phone keyboard text message write writing words world test testing fast typing swipe ink inkkey handwriting design color blue green red black white new app update back again really very much more best open close thank you too book look quick brown fox jumps over lazy dog cat car how are you doing great lovely beautiful english arabic kuwait goodnight weekend wait coming busy free ready done sure still just also first last one two three can could should would right left next need make take find give want change add use know think feel watch video photo picture sound question answer computer send share stop start now later meet see soon  مرحبا هلا سلام السلام عليكم وعليكم صباح مساء الخير النور أهلا اهلا وسهلا كيف حالك شلونك شخبارك شنو شلون وين متى ليش من إلى الى في على مع تحت فوق هذا هذي هذه ذاك وانا انا أنا انت أنت انتي هو هي نحن احنا هم عندي عندك ابي أبي ابغى اريد أريد ممكن تمام نعم لا اي إي شكرا عفوا حلو ممتاز جميل زين بخير معك معاي احب أحب احبك أحبك كثير جدا وايد الحين اليوم باجر بكرة غدا امس بعد قبل راح اروح نروح يلا تعال البيت المدرسة العمل الدوام سيارة الكويت كرة قدم لعبة ألعاب العاب صديقي صديق أمي امي أبي اخوي اختي بخير طيب زين مبروك جديد رسالة خط كتابة لوحة المفاتيح عربي العربية انجليزي تجربة اختبار سريع الكتابة السريعة السحب تطبيق اشوفك قريب وقت خير تصبح خير مع السلامة صباحك مساءك بخير يعطيك العافية ما في شي واحد اثنين ثلاثة قلم كتاب ماء قهوة شاي متى نلتقي ارسل صورة صوت فيديو افتح ارجع الحروف".split(separator:" ").map(String.init)
 static func profileKey(_ index:Int,_ key:String)->String {
  (index == 0 ? "" : "profile.\(index).")+"ink.letter."+key.unicodeScalars.map{String($0.value)}.joined(separator:"-")
 }
 static func expansion(_ recent:String,_ before:String?,_ shortcuts:[String:String])->(Int,String)? {
  guard let before = before else{return nil}
  let key = String(recent.reversed().prefix{ !$0.isWhitespace }.reversed())
  guard !key.isEmpty, key.count <= 24, let replacement = shortcuts[key.lowercased()],before.hasSuffix(key),
        before.count == key.count || before.dropLast(key.count).last?.isWhitespace == true else{return nil}
  return (key.count,replacement)
 }
 static func layout(_ requested:Int,_ width:CGFloat)->(left:CGFloat,right:CGFloat,split:Bool){
  let offset = min(width*0.23,max(0,width-300))
  return (requested == 2 ? offset:0,requested == 1 ? offset:0,requested == 3 && width >= 600)
 }
 static func distance(_ a:CGPoint,_ b:CGPoint)->CGFloat{hypot(a.x-b.x,a.y-b.y)}
 static func normalize(_ path:[CGPoint])->[CGPoint] {
  guard path.count>1 else{return path}
  var total:CGFloat=0
  for i in 1..<path.count{total += distance(path[i],path[i-1])}
  var points=[CGPoint](),j=1
  var prev:CGFloat=0
  for n in 0..<24{
   let s=total*CGFloat(n)/23
   while j<path.count-1 && prev+distance(path[j],path[j-1])<s{
    prev += distance(path[j],path[j-1]);j+=1
   }
   let a=path[j-1],b=path[j],f=(s-prev)/max(0.001,distance(a,b))
   points.append(CGPoint(x:a.x+(b.x-a.x)*f,y:a.y+(b.y-a.y)*f))
  }
  return points
 }
 static func swipe(_ path:[CGPoint],_ centers:[Character:CGPoint],_ unit:CGFloat,_ custom:[String])->String?{
  guard path.count>1 else{return nil}
  var raw=""
  for point in path{
   var limit=unit*0.68,nearest:Character?
   for (ch,pos) in centers{
    let d=distance(point,pos)
    if d<limit {limit=d;nearest=ch}
   }
   if let ch=nearest,raw.last != ch{raw.append(ch)}
  }
  guard raw.count>=2 else{return nil}
  let trace=normalize(path)
  var best=unit*0.74,choice=raw
  for w in custom+bank where w.first == raw.first && w.last == raw.last && w.count<=32 {
   let model=w.compactMap{centers[$0]}
   if model.count != w.count || model.count<2{continue}
   let score=zip(trace,normalize(model)).reduce(CGFloat.zero){$0+distance($1.0,$1.1)}/24
   if score<best {best=score;choice=w}
  }
  return choice
 }
}

extension Keys {
 var rules:[String:String] {prefs.dictionary(forKey:"rules") as? [String:String] ?? [:]}
 var slot:Int {prefs.integer(forKey:"profile")}
 var hint:String {
  switch editor {
  case "words":return ar ? "كلمات للسحب تفصلها مسافة":"Swipe words separated by spaces"
  case "name":return ar ? "اسم الخط":"Profile name"
  default:return ar ? "الاختصار ثم مسافة ثم العبارة":"Shortcut, space, then phrase"
  }
 }
 func vibrate(){
  let n = prefs.integer(forKey:"strength")
  guard n>0 else{return}
  let gen = UIImpactFeedbackGenerator(style:n<2 ? .light:n<4 ? .medium:.heavy)
  gen.impactOccurred(intensity:CGFloat(n)/4)
 }
 func startEdit(_ id:String,_ value:String = ""){
  editor = id;buffer = value;num = false;emoji = false;shift = false;drawKeys()
 }
 func finishEdit(){
  editor = "";buffer = "";num = false;emoji = false;shift = false;tools()
 }
 func saveEdit(){
  let value = buffer.trimmingCharacters(in:.whitespacesAndNewlines)
  switch editor{
  case "words":prefs.set(value.lowercased(),forKey:"words")
  case "name":prefs.set(value,forKey:"name.\(slot)")
  default:
   let parts = value.split(separator:" ",maxSplits:1).map{String($0)}
   guard let key = parts.first,key.count<=24 else {preview.text = ar ? "الاختصار من ١ إلى ٢٤ حرفاً":"Use a shortcut of 1–24 characters";return}
   var map = rules
   let replacement = parts.count == 2 ? parts[1].trimmingCharacters(in:.whitespaces):""
   if replacement.isEmpty && map[key.lowercased()] == nil {preview.text = hint;return}
   map[key.lowercased()] = replacement.isEmpty ? nil:replacement
   prefs.set(map,forKey:"rules")
  }
  finishEdit()
 }
 func row3(_ labels:[String],_ selected:Int = -1,_ action:@escaping(Int)->Void){
  let row = UIStackView()
  row.distribution = .fillEqually;row.spacing = 4
  for (i,label) in labels.enumerated(){
   let b = UIButton(type:.system)
   b.backgroundColor = selected == i ? .systemIndigo:.white
   b.setTitleColor(selected == i ? .white:.black,for:.normal)
   b.titleLabel?.adjustsFontSizeToFitWidth = true
   b.layer.cornerRadius = 7;b.setTitle(label,for:.normal)
   if label == "🌐"{b.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents)}
   else {b.addAction(UIAction{_ in action(i)},for:.touchUpInside)}
   row.addArrangedSubview(b)
  }
  stack.addArrangedSubview(row)
 }
 func tools(){
  panel = true;stack.layoutMargins = .zero
  stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
  func t(_ en:String,_ arabic:String)->String{ar ? arabic:en}
  row3([t("Back","رجوع"),t("Rename ink","تسمية الخط"),"🌐"]){[weak self] i in
   guard let s = self else{return}
   if i == 0{s.drawKeys()}else{s.startEdit("name",s.prefs.string(forKey:"name.\(s.slot)") ?? "")}
  }
  let names = (0..<5).map{ i -> String in
   let name = prefs.string(forKey:"name.\(i)") ?? ""
   return name.isEmpty ? t("Ink ","خط ")+String(i+1):name
  }
  row3(names,slot){[weak self] i in
   self?.prefs.set(i,forKey:"profile");self?.book.cache.removeAllObjects();self?.tools()
  }
  row3(ar ? ["وسط","يسار","يمين","تقسيم 600+"] : ["Center","Left","Right","Split 600+"],prefs.integer(forKey:"mode")){[weak self] i in
   self?.prefs.set(i,forKey:"mode");self?.tools()
  }
  row3([t("Buzz off","بلا اهتزاز"),"25%","50%","75%","100%"],prefs.integer(forKey:"strength")){[weak self] i in
   self?.prefs.set(i,forKey:"strength");self?.vibrate();self?.tools()
  }
  let ids = ["glide","fix","cap"]
  let labels = [t("Swipe","سحب"),t("Fix","تصحيح"),t("Caps","أحرف كبيرة")]
  row3(ids.enumerated().map{labels[$0.offset]+(prefs.bool(forKey:$0.element) ? " ✓":"")}){[weak self] i in
   guard let s = self else{return}
   s.prefs.set(!s.prefs.bool(forKey:ids[i]),forKey:ids[i]);s.tools()
  }
  row3([t("Swipe words","كلمات السحب"),t("Shortcuts","الاختصارات")]){[weak self] i in
   guard let s = self else{return}
   if i == 0{s.startEdit("words",s.prefs.string(forKey:"words") ?? "")}else{s.shortcutPage(0)}
  }
 }
 func shortcutPage(_ page:Int){
  stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
  let keys = rules.keys.sorted()
  row3([ar ? "رجوع":"Back",ar ? "إضافة +":"+ Add","🌐"]){[weak self] i in
   if i == 0{self?.tools()}else{self?.startEdit("rule")}
  }
  for key in keys.dropFirst(page*4).prefix(4){
   let pair = key+" "+(rules[key] ?? "")
   row3([pair]){[weak self] _ in self?.startEdit("rule",pair)}
  }
  if keys.count>4 {row3(["‹","›"]){[weak self] i in self?.shortcutPage(max(0,min((keys.count-1)/4,page+(i == 0 ? -1:1))))}}
 }
 @objc func gliding(_ g:UIPanGestureRecognizer){
  guard let b = g.view as? UIButton,let initial = lettersByKey.first(where:{$0.value === b})?.key else{return}
  func center(_ v:UIButton)->CGPoint{v.convert(CGPoint(x:v.bounds.midX,y:v.bounds.midY),to:view)}
  if g.state == .began {
   trace = [center(b)]
   trail.strokeColor = UIColor.systemTeal.cgColor;trail.fillColor = nil;trail.lineWidth = 4
   trail.lineCap = .round;trail.lineJoin = .round;view.layer.addSublayer(trail)
  }
  if g.state == .cancelled || g.state == .failed {trail.removeFromSuperlayer();trace = [];return}
  guard let prev = trace.last else{return}
  let p = g.location(in:view)
  let steps = min(24,1+Int(Typing3.distance(prev,p)/max(1,b.bounds.width*0.3)))
  if trace.count<512 {for i in 1...steps{
   let f = CGFloat(i)/CGFloat(steps)
   trace.append(CGPoint(x:prev.x+(p.x-prev.x)*f,y:prev.y+(p.y-prev.y)*f))
  }}
  let line = UIBezierPath();line.move(to:trace[0]);for point in trace.dropFirst(){line.addLine(to:point)}
  CATransaction.begin();CATransaction.setDisableActions(true);trail.path = line.cgPath;CATransaction.commit()
  if g.state == .ended {
   trail.removeFromSuperlayer()
   let words = (prefs.string(forKey:"words") ?? "").split(separator:" ").map{String($0)}
   let result = Typing3.swipe(trace,lettersByKey.mapValues(center),b.bounds.width+4,words) ?? String(initial)
   trace = [];press(result,keySwitch:false)
  }
 }
}

extension Keys {
 func playClick(){
  if prefs.integer(forKey:"tone") == 3 {AudioServicesPlaySystemSound(1104);return}
  sound?.enableRate = true
  sound?.rate = [Float(1),0.66,1.6][prefs.integer(forKey:"tone")]
  sound?.currentTime = 0;sound?.play()
 }
 func appearance(){
  panel = true;stack.layoutMargins = .zero
  stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
  row3(ar ? ["رجوع","ترتيب الحروف","🌐"]:["Back","Swap letters","🌐"]){[weak self] i in
   guard let s = self else{return}
   if i == 1 {s.num = false;s.emoji = false;s.shift = false;s.rearranging = true}
   s.drawKeys()
  }
  func setting(_ id:String,_ names:[String],_ offset:Int = 0){
   row3(names,prefs.integer(forKey:id)-offset){[weak self] i in
    self?.prefs.set(i+offset,forKey:id)
    if id == "tone" {self?.prefs.set(false,forKey:"mute");self?.playClick()}
    self?.appearance()
   }
  }
  row3(ar ? ["التصاميم • ١٤٤","متحرك","تلقائي"]:["Designs • 144","Live","Auto"],prefs.integer(forKey:"theme") == 8 ? 2:-1){[weak self] i in
   if i == 2 {self?.prefs.set(8,forKey:"theme");self?.drawKeys()}
   else {self?.gallery(i == 1)}
  }
  setting("height",ar ? ["صغير","عادي","كبير"]:["Small","Regular","Tall"])
  setting("shape",ar ? ["ناعم","مربع","دائري"]:["Soft","Square","Round"])
  for id in ["keyTint","keyInk"]{
   let label = id == "keyTint" ? (ar ? "مفتاح":"Key"):(ar ? "حرف":"Text")
   setting(id,[label+" ↺","🟣","🟢","🔴","🟠","⚫","⚪"])
  }
  setting("tone",ar ? ["زجاج","عميق","حاد","النظام"]:["Glass","Low","High","System"])
 }
}

private enum Catalog {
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
private final class ThemeCard:UIButton {
 var number = 0
 override func draw(_ rect:CGRect){
  Catalog.paint(number,bounds)
  let p = Catalog.colors[number]
  let step = (bounds.width-16)/10
  for j in 0..<3 {for i in 0..<10 {
   let box = CGRect(x:8+CGFloat(i)*step,y:7+CGFloat(j)*15,width:step-2,height:12)
   let key = UIBezierPath(roundedRect:box,cornerRadius:2)
   p[i == 0 || i == 9 ? 3:2].setFill();key.fill()
   if number >= 72 || (30...35).contains(number){Catalog.accent(number).setStroke();key.stroke()}
  }}
 }
}
extension Keys {
 private func gallery(_ live:Bool){
  panel = true
  stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
  row3(ar ? ["رجوع","ثابت","متحرك","تلقائي","🌐"]:["Back","Still","Live","Auto","🌐"],live ? 2:1){[weak self] i in
   guard let s = self else{return}
   if i == 0 {s.appearance()}
   else if i == 3 {s.prefs.set(8,forKey:"theme");s.drawKeys()}
   else {s.gallery(i == 2)}
  }
  let bar = stack.arrangedSubviews[0]
  bar.removeFromSuperview()
  let body = UIStackView()
  body.axis = .vertical;body.spacing = 4
  stack.addArrangedSubview(body);body.addArrangedSubview(bar)
  bar.heightAnchor.constraint(equalToConstant:38).isActive = true
  let scroll = UIScrollView()
  scroll.backgroundColor = .secondarySystemBackground
  body.addArrangedSubview(scroll)
  let grid = UIStackView()
  grid.axis = .vertical;grid.spacing = 6;grid.translatesAutoresizingMaskIntoConstraints = false
  scroll.addSubview(grid)
  let guide = scroll.contentLayoutGuide
  NSLayoutConstraint.activate([grid.topAnchor.constraint(equalTo:guide.topAnchor,constant:5),grid.bottomAnchor.constraint(equalTo:guide.bottomAnchor,constant:-5),grid.leadingAnchor.constraint(equalTo:guide.leadingAnchor,constant:5),grid.trailingAnchor.constraint(equalTo:guide.trailingAnchor,constant:-5),grid.widthAnchor.constraint(equalTo:scroll.frameLayoutGuide.widthAnchor,constant:-10)])
  let names = ar ? Catalog.arabic:Catalog.english
  let order = live ? Array(72..<144):Array(66..<72)+Array(30..<66)+Array(0..<30)
  for j in stride(from:0,to:72,by:2){
   let row = UIStackView();row.distribution = .fillEqually;row.spacing = 6
   grid.addArrangedSubview(row);row.heightAnchor.constraint(equalToConstant:82).isActive = true
   for i in j...j+1 {
    let n = order[i]
    let card = ThemeCard(frame:.zero);card.number = n;card.contentMode = .redraw
    card.layer.cornerRadius = 9;card.clipsToBounds = true
    let label = UILabel();label.textAlignment = .center;label.backgroundColor = .systemBackground
    label.font = .systemFont(ofSize:13,weight:.medium);label.adjustsFontSizeToFitWidth = true
    let active = prefs.integer(forKey:"theme") == n+9
    label.text = (active ? "✓ ":"")+names[n]
    card.accessibilityLabel = label.text;label.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(label)
    NSLayoutConstraint.activate([label.leadingAnchor.constraint(equalTo:card.leadingAnchor),label.trailingAnchor.constraint(equalTo:card.trailingAnchor),label.bottomAnchor.constraint(equalTo:card.bottomAnchor),label.heightAnchor.constraint(equalToConstant:25)])
    card.addAction(UIAction{[weak self] _ in
     self?.prefs.set(n+9,forKey:"theme")
     self?.prefs.set(0,forKey:"keyTint");self?.prefs.set(0,forKey:"keyInk")
     self?.drawKeys()
    },for:.touchUpInside)
    row.addArrangedSubview(card)
   }
  }
 }
}
