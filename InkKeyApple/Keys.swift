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
 let wallpaper = CAGradientLayer()
 override func traitCollectionDidChange(_ previous:UITraitCollection?){
  super.traitCollectionDidChange(previous)
  if isViewLoaded && !panel && previous?.userInterfaceStyle != traitCollection.userInterfaceStyle {drawKeys()}
 }
 override func viewDidLayoutSubviews(){
  super.viewDidLayoutSubviews()
  if !panel && abs(lastWidth-view.bounds.width)>1 {drawKeys()}
  CATransaction.begin();CATransaction.setDisableActions(true);wallpaper.frame = view.bounds;CATransaction.commit()
 }
 var sound: AVAudioPlayer?
 var eastern = false
 let stack = UIStackView()
 var emoji = false
 var ar = false, shift = false, num = false
 let prefs = UserDefaults.standard
 override func viewDidLoad(){
 super.viewDidLoad()
 wallpaper.startPoint = .zero;wallpaper.endPoint = CGPoint(x:1,y:1);view.layer.insertSublayer(wallpaper,at:0)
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
 let dark = theme != 0
 let pairs:[[Int]] = [[0x35216D,0x9251C6],[0x762947,0xD96C49],[0x13365D,0x197A98],[0x133E3B,0x21806F],[0x53274F,0xAA4979],[0x1C2538,0x495B76]]
 wallpaper.colors = pairs.indices.contains(theme-2) ? pairs[theme-2].map { c in
  UIColor(red:CGFloat(c >> 16)/255,green:CGFloat((c >> 8)&255)/255,blue:CGFloat(c&255)/255,alpha:1).cgColor
 } : nil
 stack.semanticContentAttribute = .forceLeftToRight
 view.backgroundColor = dark ? .darkGray : UIColor(white:0.83,alpha:1)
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
 b.backgroundColor = dark ? UIColor.black.withAlphaComponent(theme >= 2 ? 0.48:0.8):.white
 b.setTitleColor(dark ? .white:.black,for:.normal)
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
  setting("theme",ar ? ["فاتح","داكن","بنفسجي","جمر","بحر","أخضر","توت","رمادي","تلقائي"]:["Light","Dark","Iris","Fire","Sea","Leaf","Berry","Slate","Auto"])
  setting("height",ar ? ["صغير","عادي","كبير"]:["Small","Regular","Tall"])
  setting("shape",ar ? ["ناعم","مربع","دائري"]:["Soft","Square","Round"])
  for id in ["keyTint","keyInk"]{
   let label = id == "keyTint" ? (ar ? "مفتاح":"Key"):(ar ? "حرف":"Text")
   setting(id,[label+" ↺","🟣","🟢","🔴","🟠","⚫","⚪"])
  }
  setting("tone",ar ? ["زجاج","عميق","حاد","النظام"]:["Glass","Low","High","System"])
 }
}
