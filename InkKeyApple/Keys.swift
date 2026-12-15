import UIKit
import AudioToolbox
import AVFoundation
final class Keys: UIInputViewController {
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
  if textDocumentProxy.selectedText != nil {recent = "";update("")}
 }
 let wallpaper = CAGradientLayer()
 override func viewDidLayoutSubviews(){
  super.viewDidLayoutSubviews()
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
 h.priority = .defaultHigh
 h.isActive = true
 if let url = Bundle.main.url(forResource:"glass",withExtension:"wav"){
  sound = try? AVAudioPlayer(contentsOf:url);sound?.prepareToPlay()
 }
 prefs.register(defaults:["fast":true])
 drawKeys()
 }
 override func viewDidDisappear(_ animated: Bool){super.viewDidDisappear(animated);recent = "";drawKeys()}
 func drawKeys(){
 stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
 let theme = prefs.integer(forKey:"theme")
 let dark = theme != 0
 let pairs:[[Int]] = [[0x35216D,0x9251C6],[0x762947,0xD96C49],[0x13365D,0x197A98],[0x133E3B,0x21806F],[0x53274F,0xAA4979],[0x1C2538,0x495B76]]
 wallpaper.colors = pairs.indices.contains(theme-2) ? pairs[theme-2].map { c in
  UIColor(red:CGFloat(c >> 16)/255,green:CGFloat((c >> 8)&255)/255,blue:CGFloat(c&255)/255,alpha:1).cgColor
 } : nil
 stack.semanticContentAttribute = .forceLeftToRight
 view.backgroundColor = dark ? .darkGray : UIColor(white:0.83,alpha:1)
 let letters = emoji ? ["😀😆😂🤣🥹😍😎🥳","😭🤔😅🙃😇🥰😜😄","👍👋👏🙏💪🤝🤩🔥","🎮✨⚽🏆🌸💜💙⌫"] : num ? [eastern ? "١٢٣٤٥٦٧٨٩٠":"1234567890","@#$%&*-+()","!?.,:/_=⌫"] : ar ? ["ضصثقفغعهخحج","شسيبلاتنمكط","ئءؤرىةوزظدذ","أإآؤة،؟⌫"] : ["qwertyuiop","asdfghjkl","⇧zxcvbnm⌫"]
 preview.backgroundColor = .white
 preview.layer.cornerRadius = 6;preview.clipsToBounds = true
 preview.lineBreakMode = .byTruncatingHead
 stack.addArrangedSubview(preview);update("")
 var rows = [["Draw","Ink","Theme",prefs.bool(forKey:"fast") ? "Fast":"Tap",prefs.bool(forKey:"mute") ? "Muted":"Sound",prefs.bool(forKey:"fix") ? "Fix ✓":"Fix",prefs.bool(forKey:"cap") ? "Caps ✓":"Caps"]]
 rows += letters.map{$0.map{String($0)}}
 if ar && !emoji && !num { rows[4].insert(contentsOf:["لا","لأ","لإ","لآ"],at:3) }
 if num && !emoji { rows[3].insert(eastern ? "012":"٠١٢",at:0) }
 rows.append(["🌐",emoji ? "Back":"😊",num ? "ABC":"123",ar ? "EN":"ع","Space",".","↵"])
 for keys in rows {
 let row = UIStackView()
 row.semanticContentAttribute = .forceLeftToRight
 row.spacing = 4
 row.distribution = keys.first == "🌐" ? .fill:.fillEqually
 stack.addArrangedSubview(row)
 for key in keys {
 let b = UIButton(type:.system)
 b.backgroundColor = dark ? UIColor.black.withAlphaComponent(theme >= 2 ? 0.48:0.8):.white
 b.setTitleColor(dark ? .white:.black,for:.normal)
 b.layer.cornerRadius = 5
 b.titleLabel?.adjustsFontSizeToFitWidth = true
 b.setTitle(shift && key.count == 1 ? key.uppercased():key,for:.normal)
 if key == "🌐" { b.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents) }
 else {
 let fast = prefs.bool(forKey:"fast") && (key.count == 1 || ["Space","لا","لأ","لإ","لآ"].contains(key)) && !["⇧","😊"].contains(key) && !(keys.first == "🌐" && key == "ع")
 b.addAction(UIAction { [weak self] _ in self?.press(key,keySwitch:keys.first == "🌐") },for:fast ? .touchDown:.touchUpInside) }
 row.addArrangedSubview(b)
 if keys.first == "🌐",let first = row.arrangedSubviews.first,first !== b {
  b.widthAnchor.constraint(equalTo:first.widthAnchor,multiplier:key == "Space" ? 2.7:(key == "↵" ? 1.9:1)).isActive = true
 }
 }
 }
 }
 func press(_ k:String, keySwitch:Bool){
 if !prefs.bool(forKey:"mute"){sound?.currentTime = 0;sound?.play()}
 let proxy = textDocumentProxy
 switch k {
 case "Fast","Tap":prefs.set(!prefs.bool(forKey:"fast"),forKey:"fast")
 case "Draw":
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
 stack.arrangedSubviews.forEach{$0.removeFromSuperview()}
 let panel = InkPanel(full:hasFullAccess){ [weak self] in self?.drawKeys() }
 stack.addArrangedSubview(panel)
 let globe = UIButton(type:.system)
 globe.setTitle("🌐",for:.normal)
 globe.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents)
 panel.addSubview(globe);globe.frame = CGRect(x:0,y:0,width:32,height:26)
 return
 case "012","٠١٢": eastern.toggle()
 case "Theme": prefs.set((prefs.integer(forKey:"theme")+1)%8,forKey:"theme")
 case "Fix","Fix ✓","Caps","Caps ✓":
 let id = k.hasPrefix("Fix") ? "fix":"cap"
 prefs.set(!prefs.bool(forKey:id),forKey:id)
 case "EN" where keySwitch, "ع" where keySwitch: ar.toggle(); shift = false; num = false; emoji = false
 case "ABC","123": num.toggle(); emoji = false; shift = false
 case "⇧": shift.toggle()
 case "⌫": proxy.deleteBackward();recent = String(recent.dropLast());update("");return
 case "↵": proxy.insertText("\n");recent = "";update("");return
 case "Space":
 let before = prefs.bool(forKey:"fix") ? (proxy.documentContextBeforeInput ?? "") : ""
 if prefs.bool(forKey:"fix") && (before == "teh" || before.hasSuffix(" teh")) {
 for _ in 0..<3 { proxy.deleteBackward() }
 proxy.insertText("the");recent = String(recent.dropLast(3))+"the"
 }
 proxy.insertText(" ");update(" ");return
 default:
 let before = prefs.bool(forKey:"cap") ? (proxy.documentContextBeforeInput ?? "") : ""
 let cap = prefs.bool(forKey:"cap") && (before.isEmpty || before.hasSuffix(". "))
 let output = shift || cap ? k.uppercased():k
 proxy.insertText(output);update(output)
 if !shift { return }
 shift = false
 }
 drawKeys()
 }
}
