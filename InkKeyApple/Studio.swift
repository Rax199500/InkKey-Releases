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
    if i != 1 {
     Text(instructions(i)).lineSpacing(4).foregroundColor(ink).frame(maxWidth:.infinity,alignment:.leading).padding().background(card,in:RoundedRectangle(cornerRadius:18))
     testField
     Button {testing=true} label:{Text(t("Show keyboard","إظهار لوحة المفاتيح")).font(.headline).frame(maxWidth:.infinity).padding(6)}.buttonStyle(.borderedProminent).tint(rgb(0x5743BA))
    }
    if i == 7 {Button(t("Show tutorial","عرض الشرح")){done=false}}
    if i == 2 {
 LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())]){
 ForEach(0..<6,id: \.self){ n in
 VStack {
 LinearGradient(colors:pairs[n].map { c in Color(red:Double(c >> 16)/255,green:Double((c >> 8)&255)/255,blue:Double(c&255)/255) },startPoint:.topLeading,endPoint:.bottomTrailing).frame(height:74).cornerRadius(10)
 Text(arabic ? ["بنفسجي","جمر","بحر","أخضر","توت","رمادي"][n]:["Iris","Ember","Tide","Lagoon","Berry","Slate"][n]).font(.caption)}

 }
 }
 }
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
 font = custom
 photo = nil
 } catch { self.error = true }
 }.alert(arabic ? "تعذر تحميل الخط":"Unable to load font",isPresented:$error) { Button("OK") {} }
 }
}
