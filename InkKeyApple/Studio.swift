import SwiftUI
import UIKit
import UniformTypeIdentifiers
import CoreText
@main struct InkKeyApp: App {
 var body: some Scene { WindowGroup { LaunchView() } }
}
struct LaunchView: View {
 @AppStorage("tutorial3") var done = false
 @AppStorage("arabicUI") var arabic = Locale.preferredLanguages.first?.hasPrefix("ar") ?? false
 @Environment(\.accessibilityReduceMotion) var reduce
 @State var progress:CGFloat = 0
 @State var ready = false
 var body:some View {
  Group {
   if !ready {
    ZStack {
     Color.indigo.ignoresSafeArea()
     VStack(spacing:22){
      Path { p in
       p.move(to:CGPoint(x:15,y:100))
       p.addLine(to:CGPoint(x:15,y:10))
       p.addCurve(to:CGPoint(x:15,y:54),control1:CGPoint(x:96,y:0),control2:CGPoint(x:96,y:58))
       p.addLine(to:CGPoint(x:81,y:100))
      }.trim(from:0,to:progress).stroke(.white,style:StrokeStyle(lineWidth:9,lineCap:.round)).frame(width:100,height:110)
      Text("Rax Company").font(.largeTitle.bold()).foregroundColor(.white).opacity(Double(progress))
     }
    }.task {
     withAnimation(.easeInOut(duration:reduce ? 0:0.85)){progress = 1}
     if !reduce {try? await Task.sleep(nanoseconds:1_200_000_000)}
     ready = true
    }
   } else if !done {
    VStack(alignment:.leading,spacing:24){
     Button(arabic ? "English":"العربية"){arabic.toggle()}
     Text("Ink Key").font(.largeTitle.bold())
     Text(arabic ? "١. افتح الإعدادات ← عام ← لوحة المفاتيح ← لوحات المفاتيح ← أضف لوحة مفاتيح جديدة، ثم اختر Ink Key.":"1. Open Settings → General → Keyboard → Keyboards → Add New Keyboard and select Ink Key.")
     Text(arabic ? "٢. اضغط مطولاً على زر الكرة الأرضية واختر Ink Key.":"2. Hold the globe while typing and choose Ink Key.")
     Text(arabic ? "٣. اختر Draw لرسم الحروف. لا تحتاج السماح بالوصول الكامل للكتابة.":"3. Tap Draw to create letters. Leave Full Access off for regular typing.")
     Button(arabic ? "ابدأ":"Get started"){done = true}.buttonStyle(.borderedProminent)
    }.padding(28)
   } else {Studio(arabic:$arabic)}
  }.environment(\.layoutDirection,arabic ? .rightToLeft:.leftToRight)
 }
}
struct Studio: View {
 @Binding var arabic:Bool
 @AppStorage("tutorial3") var done = false
 let pairs:[[Int]] = [[0x35216D,0x9251C6],[0x762947,0xD96C49],[0x13365D,0x197A98],[0x133E3B,0x21806F],[0x53274F,0xAA4979],[0x1C2538,0x495B76]]
 @State var text = ""
 @State var font = UIFont.systemFont(ofSize: 28)
 @State var choose = false
 @State var error = false
 @State var photo: UIImage?
 @Environment(\.colorScheme) var scheme
 @FocusState var testing:Bool
 func t(_ en:String,_ ar:String)->String { arabic ? ar:en }
 var dark:Bool { scheme == .dark }
 func rgb(_ n:Int)->Color {
  Color(red:Double(n>>16)/255,green:Double((n>>8)&255)/255,blue:Double(n&255)/255)
 }
 var bg:Color {rgb(dark ? 0x151323:0xF5F5FC)}
 var card:Color {rgb(dark ? 0x25223A:0xFFFFFF)}
 var ink:Color {rgb(dark ? 0xF7F5FF:0x252040)}
 var purple:Color {rgb(dark ? 0xC6BAFF:0x5039B7)}
 var titles:[String] {
  [t("Handwriting","خط اليد"),t("Letter styles","أنماط الخطوط"),t("Appearance","المظهر"),
   t("Size & shape","الحجم والشكل"),t("Keyboard Customization","تخصيص لوحة المفاتيح"),
   t("Sound & typing","الصوت والكتابة"),t("Signature","التوقيع"),t("Keyboard setup","إعداد لوحة المفاتيح"),t("Keyboard settings","إعدادات لوحة المفاتيح")]
 }
 var captions:[String] {
  [t("Draw letters and switch profiles","ارسم الحروف وبدّل بين الخطوط"),
   t("Import and try a font","استورد خطًا وجرّبه"),
   t("Themes and key colors","السمات وألوان المفاتيح"),
   t("Adjust height and key corners","عدّل الارتفاع وشكل المفاتيح"),
   t("Swap letters or change the layout","بدّل الحروف أو غيّر التخطيط"),
   t("Clicks, vibration and shortcuts","النقرات والاهتزاز والاختصارات"),
   t("Draw, save and copy a signature","ارسم توقيعك واحفظه وانسخه"),
   t("Enable or choose Ink Key","تفعيل لوحة Ink Key أو اختيارها")]
 }
 var header:some View {
  HStack(spacing:8){
   Image(uiImage:UIImage(named:"ink.png") ?? UIImage()).resizable().frame(width:48,height:48).clipShape(RoundedRectangle(cornerRadius:12))
   Text("Ink Key").font(.system(size:27,weight:.bold,design:.rounded)).foregroundColor(ink).lineLimit(1).minimumScaleFactor(0.65)
   Spacer(minLength:0)
   Button(arabic ? "English":"العربية"){arabic.toggle()}.font(.subheadline.bold()).padding(.horizontal,13).frame(minHeight:44).background(purple.opacity(0.1),in:RoundedRectangle(cornerRadius:16))
   NavigationLink(value:8){Image(systemName:"gearshape").font(.title2).frame(width:46,height:44).background(purple.opacity(0.1),in:RoundedRectangle(cornerRadius:16))}
    .accessibilityLabel(titles[8])
  }.environment(\.layoutDirection,.leftToRight)
 }
 func tile(_ i:Int)->some View {
  let symbols=["pencil","textformat","paintpalette","arrow.left.and.right","arrow.up.and.down.and.arrow.left.and.right","speaker.wave.2","signature","keyboard"]
  let colors=[0xC6F5E6,0xF9E2F2,0xEDE2FF,0xD9E9FF,0xC6F5E6,0xFFE4D0,0xD4F1FC,0xE7E6F1]
  return NavigationLink(value:i){
   HStack(spacing:12){
    Image(systemName:symbols[i]).font(.system(size:20,weight:.medium)).foregroundColor(rgb(0x292449))
     .frame(width:46,height:46).background(rgb(colors[i]),in:RoundedRectangle(cornerRadius:14))
    VStack(alignment:.leading,spacing:3){
     Text(titles[i]).font(.headline).foregroundColor(ink)
     Text(captions[i]).font(.footnote).foregroundColor(dark ? rgb(0xCCC6E6):rgb(0x625E7A))
    }.multilineTextAlignment(.leading)
    Spacer(minLength:0)
    Image(systemName:"chevron.forward").font(.subheadline.bold()).foregroundColor(purple.opacity(0.7))
   }.padding(.horizontal,12).padding(.vertical,10).background(card,in:RoundedRectangle(cornerRadius:18)).shadow(color:.black.opacity(0.045),radius:2,y:1)
  }.buttonStyle(.plain)
 }
 var testField:some View {
  HStack{
   Image(systemName:"keyboard").foregroundColor(purple)
   TextField(t("Try your keyboard","جرّب لوحة المفاتيح"),text:$text).focused($testing).submitLabel(.done).onSubmit{testing=false}
   if testing {Button(t("Done","تم")){testing=false}}
  }.padding(14).background(card,in:RoundedRectangle(cornerRadius:16))
 }
 var body:some View {
  NavigationStack {
   ScrollView {
    VStack(alignment:.leading,spacing:10){
     header.padding(.bottom,6)
     Text(t("My keyboard","لوحة مفاتيحي")).font(.headline).foregroundColor(ink)
     ForEach(0..<8,id:\.self){i in tile(i)}
     testField
    }.padding(16)
   }.background(bg.ignoresSafeArea()).scrollDismissesKeyboard(.interactively)
   .navigationBarHidden(true)
   .navigationDestination(for:Int.self){i in detail(i)}
  }.tint(purple)
 }
 func instructions(_ i:Int)->String {
  switch i {
  case 0:return t("Tap Draw on Ink Key. Choose abc, ABC, عربي or 123. Trace a letter and tap Save ›. To switch profiles, tap ⚙ before drawing. Other apps control their own text fonts.","اضغط Draw ثم اختر الحرف وارسمه واضغط Save. لتبديل الخط اضغط ⚙ قبل الرسم. تتحكم التطبيقات الأخرى بخط النص.")
  case 2:return t("Tap Theme → Designs • 144. Browse Still or Live and tap a preview to apply its colors. Customize Key and Text afterward. Auto follows light and dark mode.","اضغط Theme ثم التصاميم. اختر ثابت أو متحرك واضغط على المعاينة لتطبيق ألوانها. يمكنك بعدها تغيير ألوان الأزرار والحروف. اختر تلقائي لمتابعة مظهر الجهاز.")
  case 3:return t("Tap Theme. Choose Small, Regular or Tall, then Soft, Square or Round.","اضغط Theme واختر الحجم ثم شكل المفاتيح.")
  case 4:return t("Tap Theme → Swap letters. Tap two letters to exchange them, then Done. Tap ⚙ for left, right or split mode.","اضغط Theme ثم ترتيب الحروف. اختر حرفين لتبديلهما ثم اضغط Done. اضغط ⚙ للوضع الأيسر أو الأيمن أو التقسيم.")
  case 5:return t("Tap Sound to mute clicks or Theme to choose a tone. Tap ⚙ for vibration, swipe typing and shortcuts. Fast types on touch when swipe is off.","اضغط Sound لكتم النقرات أو Theme لاختيار الصوت. اضغط ⚙ للاهتزاز والسحب والاختصارات. يعمل Fast عند اللمس مع إيقاف السحب.")
  case 6:return t("Tap Ink, draw and tap Save. Load restores your signature. Copy requires Full Access and puts an image on the clipboard for two minutes. Paste into a compatible app.","اضغط Ink وارسم توقيعك ثم Save. استخدم Load لاستعادته. يتطلب Copy السماح بالوصول الكامل وينسخ الصورة لدقيقتين. الصقها في تطبيق متوافق.")
  case 7:return t("Settings → General → Keyboard → Keyboards → Add New Keyboard → Ink Key. Hold the globe while typing to select it. Full Access is optional for signature copying.","الإعدادات ← عام ← لوحة المفاتيح ← لوحات المفاتيح ← أضف لوحة مفاتيح جديدة ← Ink Key. اضغط مطولًا على الكرة الأرضية لاختيارها. الوصول الكامل اختياري لنسخ التوقيع.")
  default:return t("Tap ⚙ on Ink Key to change handwriting profiles, vibration, shortcuts, swipe typing and layout.","اضغط ⚙ على لوحة Ink Key لتغيير ملفات الخط والاهتزاز والاختصارات والكتابة بالسحب والتخطيط.")
  }
 }
 func detail(_ i:Int)->some View {
  ScrollView {
   VStack(alignment:.leading,spacing:16){
    if i == 7 {
     Text(instructions(i)).padding()
     Button(t("Show tutorial","عرض الشرح")){done=false}
     testField
    }else{Workshop(i:i,ar:arabic)}
 if i == 1 {
 Button(arabic ? "استيراد خط":"Import TTF or OTF") { choose = true }
 TextEditor(text:$text).focused($testing).font(Font(font as CTFont)).frame(minHeight:140)
 .onChange(of:text) { _ in photo = nil }
 Button(arabic ? "إنشاء صورة":"Render image") {
 let renderer = ImageRenderer(content: Text(text).font(Font(font as CTFont)).foregroundColor(.black).padding(24).frame(width:360).background(Color.white))
 renderer.scale = 3
 photo = renderer.uiImage
 }.disabled(text.isEmpty || text.count > 400 || text.filter{$0 == "\n"}.count > 32)
 if let pic = photo {
 ShareLink(item: Image(uiImage:pic), preview: SharePreview("InkKey",image: Image(uiImage:pic))) { Label(arabic ? "مشاركة الصورة":"Share image",systemImage:"square.and.arrow.up") }
 }
 Text(arabic ? "حتى ٤٠٠ حرف و٣٢ سطراً. الخط للصورة فقط.":"Up to 400 characters and 32 line breaks. The font applies to this image.")
 }
   }.padding(16)
  }.background(bg.ignoresSafeArea()).navigationTitle(titles[i]).navigationBarTitleDisplayMode(.inline)
  .toolbar(.visible,for:.navigationBar).scrollDismissesKeyboard(.interactively)
  .fileImporter(isPresented:$choose,allowedContentTypes:[.font]) { response in
 do {
 let url = try response.get()
 let access = url.startAccessingSecurityScopedResource()
 defer { if access { url.stopAccessingSecurityScopedResource() } }
 let data = try Data(contentsOf:url)
 guard let provider = CGDataProvider(data:data as CFData), let f = CGFont(provider), let name = f.postScriptName else { error = true; return }
 CTFontManagerRegisterGraphicsFont(f,nil)
 guard let custom = UIFont(name:name as String,size:28) else { error = true; return }
 try data.write(to:Bridge.url("font"),options:.atomic)
 font = custom
 photo = nil
 } catch { self.error = true }
 }.alert(arabic ? "تعذر تحميل الخط":"Unable to load font",isPresented:$error) { Button("OK") {} }
 }
}

import AVFoundation
import PencilKit
import AudioToolbox
struct Workshop:View {
 let i:Int
 let ar:Bool
 func t(_ a:String,_ b:String)->String{ar ? b:a}
 let p = UserDefaults.standard
 @AppStorage("voice") var voice = 0
 @AppStorage("volume") var volume = 75
 @AppStorage("mute") var mute = false
 @AppStorage("fix") var fix = false
 @AppStorage("cap") var cap = false
 @AppStorage("fast") var fast = true
 @AppStorage("glide") var glide = false
 @AppStorage("strength") var strength = 0
 @AppStorage("compact") var compact = false
 @AppStorage("variants") var variants = true
 @AppStorage("strip") var strip = true
 @AppStorage("style") var style = 0
 @AppStorage("theme") var theme = 8
 @AppStorage("profile") var profile = 0
 @AppStorage("useInk") var useInk = true
 @AppStorage("mode") var mode = 0
 @AppStorage("board") var board = 308
 @AppStorage("width") var width = 100
 @AppStorage("gap") var gap = 4
 @AppStorage("radius") var radius = 5
 @AppStorage("shape") var shape = 0
 @AppStorage("size") var size = 20
 @AppStorage("ball") var ball = 96
 @AppStorage("base") var base = 0xabdeda
 @AppStorage("fill") var fill = 0xffffff
 @AppStorage("fg") var fg = 0x161427
 @AppStorage("paintKeys") var paintKeys = false
 @AppStorage("paintLetters") var paintLetters = false
 @AppStorage("paintBase") var paintBase = false
 @AppStorage("usePhoto") var usePhoto = false
 @AppStorage("emojiIcon") var emojiIcon = "😊"
 @AppStorage("langIcon") var langIcon = "🌐"
 @AppStorage("words") var words = ""
 @AppStorage("shortcuts39") var shortcuts = ""
 @State var player:AVAudioPlayer?
 @State var importing = false
 @State var notice = ""
 @State var search = ""
 @State var live = false
 @State var language = 0
 @State var selected = ""
 @State var addition = ""
 @State var rows = Bridge.standard
 @State var weights = [String:Int]()
 @FocusState var focus:Bool
 @State var test = ""
 var body:some View {
  VStack(alignment:.leading,spacing:14){
   if i == 0 || i == 6 {InkDesk(signature:i == 6,ar:ar,profile:$profile,useInk:$useInk)}
   if i == 5 {soundPanel}
   if i == 5 || i == 8 {typing}
   if i == 1 {styles}
   if i == 2 {themes}
   if i == 3 {sizes}
   if i == 4 {layout}
   Divider()
   Button(action:send){Label(t("Copy settings for keyboard","نسخ الإعدادات للوحة"),systemImage:"doc.on.doc").frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent)
   Text(t("Replaces your clipboard for 2 minutes. Open Ink Key below and tap ↓ to apply this page. Requires Allow Full Access. Drawing transfers include saved changes only.","يستبدل الحافظة لمدة دقيقتين. افتح لوحة Ink Key أدناه واضغط ↓ لتطبيق هذه الصفحة. يتطلب السماح بالوصول الكامل. احفظ الرسم قبل النقل.")).font(.footnote)
   TextField(t("Test Ink Key","جرّب اللوحة"),text:$test).textFieldStyle(.roundedBorder).focused($focus)
  }.padding(14).background(Color(uiColor:.secondarySystemGroupedBackground),in:RoundedRectangle(cornerRadius:18)).tint(.indigo)
  .onAppear{for j in 0..<2 {if let list = p.stringArray(forKey:Bridge.ids[j]){rows[j] = list}};weights = p.dictionary(forKey:"weights") as? [String:Int] ?? [:]}
  .alert(notice,isPresented:Binding(get:{!notice.isEmpty},set:{if !$0{notice = ""}})){Button("OK"){notice = ""}}
 }
 func send(){
  var d:[String:Any] = ["version":39]
  var file = ""
  switch i {
  case 5,8:
   d["fix"] = fix;d["cap"] = cap;d["fast"] = fast;d["glide"] = glide;d["strength"] = strength;d["words"] = words
   d["compact"] = compact;d["variants"] = variants
   if i == 5 {d["voice"] = voice;d["volume"] = volume;d["mute"] = mute;if voice == 8{file = "clip.caf"}}
   var rules = [String:String]()
   for line in shortcuts.split(separator:"\n"){
    let pair = line.split(separator:"=",maxSplits:1).map{String($0).trimmingCharacters(in:.whitespaces)}
    guard pair.count == 2,!pair[0].isEmpty,!pair[1].isEmpty else{notice = t("Use shortcut=phrase","اكتب اختصار=عبارة");return}
    rules[pair[0]] = pair[1]
   }
   if !rules.isEmpty || p.bool(forKey:"rulesEdited"){d["rules"] = rules}
  case 1:d["style"] = style;d["strip"] = strip;if style == 5{file = "font"}
  case 2:
   d["theme"] = theme;d["fill"] = fill;d["fg"] = fg;d["base"] = base;d["paintBase"] = paintBase;d["paintKeys"] = paintKeys;d["paintLetters"] = paintLetters;d["usePhoto"] = usePhoto;d["keyTint"] = 0;d["keyInk"] = 0
   if usePhoto {file = "photo"}
  case 3:
   d["mode"] = mode;d["board"] = board;d["width"] = width;d["gap"] = gap;d["radius"] = radius;d["shape"] = shape;d["size"] = size;d["ball"] = ball
  case 4:
   d["enRows"] = rows[0];d["arRows"] = rows[1];d["weights"] = weights
   d["emojiIcon"] = String(emojiIcon.prefix(4));d["langIcon"] = String(langIcon.prefix(4))
  case 0,6:
   if i == 0 {d["profile"] = profile;d["useInk"] = useInk}
   let keys = i == 6 ? ["savedInkSignature"]:LetterBook.groups.flatMap{$0}.map{Bridge.letter(profile,$0)}
   for key in keys {if let data = p.data(forKey:key){d[key] = data}}
   if i == 6 && d.count == 1 {notice = t("Save your signature first","احفظ التوقيع أولاً");return}
  default:return
  }
  if !file.isEmpty {
   guard let data = try? Data(contentsOf:Bridge.url(file)) else{notice = t("Import a file first","استورد الملف أولاً");return}
   d[file] = data
  }
  guard let data = try? PropertyListSerialization.data(fromPropertyList:d,format:.binary,options:0),data.count <= 12000000 else{notice = t("Settings too large","الملف كبير جداً");return}
  UIPasteboard.general.setItems([[Bridge.type:data]],options:[.localOnly:true,.expirationDate:Date().addingTimeInterval(120)])
  focus = true
 }
 func slider(_ title:String,_ v:Binding<Int>,_ lo:Int,_ hi:Int)->some View{
  VStack{HStack{Text(title);Spacer();Text(String(v.wrappedValue)).monospacedDigit()}
   Slider(value:Binding(get:{Double(v.wrappedValue)},set:{v.wrappedValue = Int($0)}),in:Double(lo)...Double(hi),step:1)}
 }
 var typing:some View{
  Group {
   Toggle(t("Auto-fix common typos","تصحيح الأخطاء الشائعة"),isOn:$fix)
   Toggle(t("Capitalize English sentences","تكبير أول حرف إنجليزي"),isOn:$cap)
   Toggle(t("Fast typing","الكتابة السريعة"),isOn:$fast)
   Toggle(t("Swipe typing","الكتابة بالسحب"),isOn:$glide)
   Toggle(t("Compact Arabic layout","تخطيط عربي مختصر"),isOn:$compact)
   Toggle(t("Hold ا or ل for variants","اضغط مطولاً على ا أو ل"),isOn:$variants)
   slider(t("Vibration • 0–4","قوة الاهتزاز"),$strength,0,4)
   TextField(t("Extra swipe words","كلمات إضافية للسحب"),text:$words).textFieldStyle(.roundedBorder)
   Text(t("Shortcuts • one per line, e.g. brb=Be right back","الاختصارات • سطر لكل اختصار مثل س=سلام")).font(.subheadline)
   TextEditor(text:$shortcuts).frame(height:95).autocorrectionDisabled().textInputAutocapitalization(.never).onChange(of:shortcuts){_ in p.set(true,forKey:"rulesEdited")}
  }
 }
 var soundPanel:some View {
  VStack(spacing:12){
   Toggle(t("Keyboard clicks","أصوات الأزرار"),isOn:Binding(get:{!mute},set:{mute = !$0}))
   slider(t("Click volume %","مستوى النقر ٪"),$volume,0,100).disabled(voice == 2)
   LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())]){
    ForEach(0..<9,id:\.self){n in
     Button{voice = n;previewSound()} label:{
      VStack{Image(systemName:"waveform").font(.title2)
       Text((ar ? ["الأصلي","زجاج","صوت النظام","فقاعة","خشب","جرس","ناعم","ميكانيكي","صوتي"]:["Ink Key","Glass","System","Bubble","Wood","Chime","Soft","Mechanical","My MP3"])[n])}
       .frame(maxWidth:.infinity,minHeight:70).background(Color.indigo.opacity(voice == n ? 0.23:0.06),in:RoundedRectangle(cornerRadius:12))
     }
    }
   }
   Button(t("Import MP3","استيراد MP3")){importing = true}
   Text(t("Uses the first 0.35 seconds. System volume follows iOS.","يُستخدم أول ٠٫٣٥ ثانية. يتحكم النظام بمستوى صوت النظام.")).font(.caption)
   Button(t("Preview sound","معاينة الصوت")){previewSound()}.buttonStyle(.bordered)
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.mp3,.wav]){result in
   do{
    let u = try result.get();let access = u.startAccessingSecurityScopedResource()
    defer{if access{u.stopAccessingSecurityScopedResource()}}
    let f = try AVAudioFile(forReading:u)
    let frames = AVAudioFrameCount(min(Double(f.length),f.processingFormat.sampleRate*0.35))
    guard frames>0,let b = AVAudioPCMBuffer(pcmFormat:f.processingFormat,frameCapacity:frames) else{throw CocoaError(.fileReadCorruptFile)}
    try f.read(into:b)
    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("preview.caf")
    do{let out = try AVAudioFile(forWriting:tmp,settings:f.processingFormat.settings);try out.write(from:b)}
    try Data(contentsOf:tmp).write(to:Bridge.url("clip.caf"),options:.atomic)
    voice = 8;previewSound()
   }catch{notice = t("Cannot open this sound","تعذّر فتح الصوت")}
  }
 }
 func previewSound(){
  player?.stop()
  if voice == 2 {AudioServicesPlaySystemSound(1104);return}
  player = Bridge.audio(voice);player?.volume = Float(volume)/100
  if player?.play() != true {notice = t("Choose a sound file first","اختر ملف الصوت أولاً")}
 }

 var styles:some View{
  VStack{
   Picker(t("Key lettering","خط الأزرار"),selection:$style){
    ForEach(0..<6,id:\.self){j in Text((ar ? ["عادي","عريض","مائل","مستدير","ثابت","الخط المستورد"]:["Regular","Bold","Italic","Rounded","Mono","Imported"])[j]).tag(j)}
   }
   Text("Ink Key • حبر").font(Font(Bridge.face(style,26) as CTFont))
   Toggle(t("Live handwriting strip","معاينة الكتابة المباشرة"),isOn:$strip)
  }
 }
 func wheel(_ name:String,_ value:Binding<Int>,_ on:Binding<Bool>)->some View{
  HStack {
   Toggle(name,isOn:on)
   ColorPicker("",selection:Binding(get:{Color(uiColor:Catalog.rgb(value.wrappedValue))},set:{c in
    var r:CGFloat = 0,g:CGFloat = 0,b:CGFloat = 0,a:CGFloat = 0
    UIColor(c).getRed(&r,green:&g,blue:&b,alpha:&a)
    value.wrappedValue = Int(r*255)*65536+Int(g*255)*256+Int(b*255);on.wrappedValue = true
   }),supportsOpacity:false).labelsHidden()
  }
 }
 var themes:some View{
  VStack(spacing:12){
   TextField(t("Search designs","بحث في التصاميم"),text:$search).textFieldStyle(.roundedBorder)
   HStack{Button(t("Auto","تلقائي")){theme = 8;resetColors()}
    Picker("",selection:$live){Text(t("Still","ثابت")).tag(false);Text(t("Live","متحرك")).tag(true)}.pickerStyle(.segmented)}
   wheel(t("Background","الخلفية"),$base,$paintBase)
   wheel(t("Keys","الأزرار"),$fill,$paintKeys)
   wheel(t("Letters","الحروف"),$fg,$paintLetters)
   Toggle(t("Use photo","استخدام صورة"),isOn:$usePhoto)
   Button(t("Choose background photo","اختيار صورة خلفية")){importing = true}
   Text(theme == 8 ? t("Automatic","تلقائي"):(ar ? Catalog.arabic:Catalog.english)[theme-9]).bold()
   LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())]){
    ForEach((live ? Array(72..<144):Array(0..<72)).filter{search.isEmpty || (Catalog.english[$0]+Catalog.arabic[$0]).localizedCaseInsensitiveContains(search)},id:\.self){n in
     Button{theme = n+9;resetColors()} label:{
      VStack{Image(uiImage:Catalog.sample(n)).resizable().scaledToFit().cornerRadius(9)
       Text((theme == n+9 ? "✓ ":"")+(ar ? Catalog.arabic:Catalog.english)[n]).font(.caption).lineLimit(1).minimumScaleFactor(0.65)}
     }
    }
   }
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.image]){result in
   do{
    let u = try result.get();let access = u.startAccessingSecurityScopedResource()
    defer{if access{u.stopAccessingSecurityScopedResource()}}
    guard let pic = UIImage(contentsOfFile:u.path)?.preparingThumbnail(of:CGSize(width:1200,height:900)),let data = pic.jpegData(compressionQuality:0.8) else{throw CocoaError(.fileReadCorruptFile)}
    try data.write(to:Bridge.url("photo"),options:.atomic);usePhoto = true
   }catch{notice = t("Cannot load photo","تعذر فتح الصورة")}
  }
 }
 func resetColors(){paintKeys = false;paintBase = false;paintLetters = false;usePhoto = false}
 var sizes:some View{
  VStack(spacing:12){
   Picker("",selection:$mode){
    ForEach(0..<4,id:\.self){n in Text((ar ? ["وسط","يسار","يمين","منقسم"]:["Center","Left","Right","Split"])[n]).tag(n)}
   }.pickerStyle(.segmented)
   HStack(spacing:CGFloat(gap)){
    ForEach(["A","B","C","ع","ب"],id:\.self){k in
     Text(k).font(.system(size:CGFloat(size))).frame(maxWidth:.infinity).frame(height:CGFloat(board)/6).background(Color.white,in:RoundedRectangle(cornerRadius:Bridge.round(shape,radius))).foregroundColor(.black).scaleEffect(shape == 5 ? CGFloat(ball)/100:1)
    }
   }.padding(8).background(Color.indigo.opacity(0.22)).scaleEffect(x:CGFloat(width)/100,y:1)
   Picker(t("Key shape","شكل الزر"),selection:$shape){
    ForEach(0..<6,id:\.self){n in Text((ar ? ["مخصص","مربع","مستدير","كبسولة","ورقة","كرة"]:["Custom","Square","Round","Pill","Leaf","Ball"])[n]).tag(n)}
   }
   Group{
    slider(t("Height","الارتفاع"),$board,248,410)
    slider(t("Width %","العرض ٪"),$width,75,100)
    slider(t("Spacing","التباعد"),$gap,1,8)
    slider(t("Letters","الحروف"),$size,14,34)
    slider(t("Corners","الزوايا"),$radius,0,24)
    if shape == 5{slider(t("Ball size %","حجم الكرة ٪"),$ball,65,100)}
   }
   Button(t("Reset sizing","استعادة الحجم")){width = 100;board = 308;size = 20;gap = 4;radius = 5;shape = 0;mode = 0;ball = 96}
  }
 }
 var layout:some View {
  VStack(spacing:14){
   Picker("",selection:$language){Text("ABC").tag(0);Text("عربي").tag(1)}.pickerStyle(.segmented).onChange(of:language){_ in selected = ""}
   Text(t("Tap two keys to swap. Select one to resize or delete.","اضغط زرين للتبديل أو اختر زرًا لتغيير حجمه أو حذفه.")).font(.footnote)
   ForEach(0..<3,id:\.self){r in
    HStack(spacing:2){
     ForEach(rows[language][r].map{String($0)},id:\.self){k in
      Button(k){pick(k)}.frame(maxWidth:.infinity,minHeight:42).background(Color.indigo.opacity(selected == k ? 0.35:0.09),in:RoundedRectangle(cornerRadius:6))
     }
    }.environment(\.layoutDirection,.leftToRight)
   }
   if !selected.isEmpty{
    slider(selected+" %",Binding(get:{weights[selected] ?? 100},set:{weights[selected] = $0;p.set(weights,forKey:"weights")}),65,155)
    Button(t("Delete selected key","حذف الزر المحدد"),role:.destructive){
     if let r = rows[language].firstIndex(where:{$0.contains(selected)}),rows[language][r].count>1{rows[language][r] = rows[language][r].replacingOccurrences(of:selected,with:"");persist()}
    }
   }
   HStack{TextField(t("Letter or digit","حرف أو رقم"),text:$addition).textFieldStyle(.roundedBorder).textInputAutocapitalization(.never)
    Button(t("Add key","إضافة زر")){
     guard addition.count == 1,let c = addition.first,c.isLetter || c.isNumber,!rows[language].joined().contains(c),let r = rows[language].firstIndex(where:{$0.count<11}) else{notice = t("Choose one unused letter or number. Maximum 11 per row.","اختر حرفاً أو رقماً جديداً. الحد ١١ في الصف.");return}
     rows[language][r] += addition;addition = "";persist()
    }}
   HStack{Text(t("Emoji","إيموجي"));TextField("😊",text:$emojiIcon);Text(t("Language","اللغة"));TextField("🌐",text:$langIcon)}.textFieldStyle(.roundedBorder)
   Button(t("Restore layout","استعادة الترتيب")){rows = Bridge.standard;weights = [:];emojiIcon = "😊";langIcon = "🌐";p.removeObject(forKey:"weights");persist()}
  }
 }
 func persist(){for j in 0..<2{p.set(rows[j],forKey:Bridge.ids[j])};selected = ""}
 func pick(_ k:String){
  if selected.isEmpty{selected = k;return}
  for j in 0..<3{rows[language][j] = rows[language][j].map{String($0) == k ? selected:(String($0) == selected ? k:String($0))}.joined()}
  persist()
 }
}

struct Paper39:UIViewRepresentable {
 let paper:PKCanvasView
 func makeUIView(context:Context)->PKCanvasView{paper}
 func updateUIView(_ v:PKCanvasView,context:Context){}
}
struct InkDesk:View{
 let signature:Bool
 let ar:Bool
 @Binding var profile:Int
 @Binding var useInk:Bool
 @State var group = 0
 @State var index = 0
 @State var guide = true
 @State var full = false
 @State var confirm = false
 @State var thickness = 5.0
 @State var paper = PKCanvasView()
 @State var status = ""
 func t(_ a:String,_ b:String)->String{ar ? b:a}
 var list:[String]{LetterBook.groups[group]}
 var glyph:String{list[min(index,list.count-1)]}
 var key:String{signature ? "savedInkSignature":Bridge.letter(profile,glyph)}
 func load(){
  let data = UserDefaults.standard.data(forKey:key) ?? Data()
  var d = (try? PKDrawing(data:data)) ?? PKDrawing()
  if !d.strokes.isEmpty {
   let r = d.bounds
   let f = min(1,260/max(1,r.width),250/max(1,r.height))
   d.transform(using:CGAffineTransform(a:f,b:0,c:0,d:f,tx:8-r.minX*f,ty:8-r.minY*f))
  }
  paper.drawing = d
  paper.undoManager?.removeAllActions()
 }
 func save(){
  guard !paper.drawing.strokes.isEmpty else{status = t("Draw first","ارسم أولاً");return}
  UserDefaults.standard.set(paper.drawing.dataRepresentation(),forKey:key)
  status = t("Saved","تم الحفظ")+" "+(signature ? "✓":glyph)
 }
 func tool(){paper.tool = PKInkingTool(.pen,color:.black,width:CGFloat(thickness))}
 var body:some View{
  VStack(spacing:12){
   if !signature{
    Toggle(t("Handwritten keys","حروف بخط اليد"),isOn:$useInk)
    Picker(t("Profile","ملف الخط"),selection:$profile){ForEach(0..<5,id:\.self){Text("\($0+1)").tag($0)}}.pickerStyle(.segmented).onChange(of:profile){_ in load()}
    Picker("",selection:$group){Text("abc").tag(0);Text("ABC").tag(1);Text("عربي").tag(2);Text("123").tag(3)}.pickerStyle(.segmented).onChange(of:group){_ in index = 0;load()}
    ScrollView(.horizontal){HStack{ForEach(list.indices,id:\.self){j in Button(list[j]){index = j;load()}.frame(width:38,height:40).background(Color.indigo.opacity(index == j ? 0.25:0.05))}}}
   }
   if !full{sheet.frame(height:280)}
   controls
   HStack{Text(t("Pen","القلم"));Slider(value:$thickness,in:1...14).onChange(of:thickness){_ in tool()}}
   Button(t("Delete saved drawing","حذف الرسم المحفوظ"),role:.destructive){confirm = true}
   Text(status).font(.footnote)
  }.onAppear{paper.isOpaque = false;paper.backgroundColor = .clear;paper.drawingPolicy = .anyInput;paper.isScrollEnabled = false;paper.overrideUserInterfaceStyle = .light;tool();load()}
  .confirmationDialog(t("Delete saved ink?","حذف الخط المحفوظ؟"),isPresented:$confirm){
   Button(t("Delete this drawing","حذف هذا الرسم"),role:.destructive){UserDefaults.standard.set(Data(),forKey:key);load()}
   if !signature{Button(t("Delete this language in this profile","حذف اللغة لهذا الملف"),role:.destructive){
    let groups = group<2 ? [0,1]:[group]
    for g in groups{for k in LetterBook.groups[g]{UserDefaults.standard.set(Data(),forKey:Bridge.letter(profile,k))}}
    load()
   }}
  }.fullScreenCover(isPresented:$full){VStack{sheet;controls;Text(status).font(.caption)}.padding(5)}
 }
 var sheet:some View{
  ZStack{
   Color.white
   VStack{ForEach(0..<3,id:\.self){_ in Spacer();Divider().background(Color.gray)}}.padding(.bottom,36)
   if guide && !signature {Text(glyph).font(.system(size:175)).foregroundColor(.black.opacity(0.32))}
   Paper39(paper:paper)
  }.clipped().overlay(alignment:.topTrailing){
   Button{full.toggle()}label:{Image(systemName:full ? "arrow.down.right.and.arrow.up.left":"arrow.up.left.and.arrow.down.right").padding(12).background(Color.indigo,in:Circle()).foregroundColor(.white)}
  }.environment(\.layoutDirection,.leftToRight)
 }
 var controls:some View{
  HStack{
   Button{paper.undoManager?.undo()}label:{Image(systemName:"arrow.uturn.backward")}
   Button(t("Clear","مسح")){paper.drawing = PKDrawing()}
   if !signature{
    Button{guide.toggle()}label:{Image(systemName:guide ? "eye":"eye.slash")}
    Button("‹"){index = (index+list.count-1)%list.count;load()}
   }
   Button(t("Save","حفظ")){save()}.buttonStyle(.borderedProminent)
   if !signature{Button(t("Save ›","حفظ ›")){if !paper.drawing.strokes.isEmpty{save();index = (index+1)%list.count;load()}}}
  }.buttonStyle(.bordered).controlSize(.small).lineLimit(1).minimumScaleFactor(0.65)
 }
}
