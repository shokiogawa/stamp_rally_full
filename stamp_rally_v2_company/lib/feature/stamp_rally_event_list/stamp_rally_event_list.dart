import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/repository/stamp_repository.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/fetch_stamp_rally_event_list_provider.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/selected_event_provider.dart';
import 'package:stamp_rally_v2_fvm/core/provider/place/fetch_place_and_stamped_provider.dart';
import 'package:stamp_rally_v2_fvm/core/service/place_and_stamped.service.dart';
import 'package:stamp_rally_v2_fvm/core/router/router.dart';
import 'package:stamp_rally_v2_fvm/core/participation/participation.dart';
import 'package:stamp_rally_v2_fvm/feature/settings/pages/setting_page.dart';
import 'package:stamp_rally_v2_fvm/feature/stamp_rally_event_home/stamp_rally_event_home.dart';
import 'package:stamp_rally_v2_fvm/core/service/open_another_url_service.dart';

const _green = Color(0xFF176344);
const _paper = Color(0xFFF7F6EF);

final travelProgressProvider = FutureProvider.autoDispose.family<(int,int),String>((ref, code) async {
  final places = await ref.watch(placeAndStampedServceProvider).fetchPlaceListByCode(code);
  return (places.where((p) => p.isStamped).length, places.length);
});

final travelCollectionProvider = FutureProvider.autoDispose.family<List<String>,String>((ref,code) async {
  final stamps = await ref.watch(stampRepositoryProvider).fetchList(code);
  return stamps.map((s) => s.placeName.isEmpty ? s.historicSpotId : s.placeName).toList();
});

class StampRallyEventListPage extends ConsumerStatefulWidget {
  const StampRallyEventListPage({super.key});
  static void push(BuildContext context) => const StampRallyEventListPageRoute().push(context);
  static void go(BuildContext context) => const StampRallyEventListPageRoute().go(context);
  static void pushReplacement(BuildContext context) => const StampRallyEventListPageRoute().pushReplacement(context);
  @override
  ConsumerState<StampRallyEventListPage> createState() => _TravelHomeState();
}

class _TravelHomeState extends ConsumerState<StampRallyEventListPage> {
  int tab = 0;
  String query = '';
  int filter = 0;

  void openEvent(StampRallyEventModel e) {
    final code = e.code ?? '';
    final url = e.placeDataListCsv ?? '';
    if (code.isEmpty || url.isEmpty) return;
    ref.read(selectedEventProvider.notifier).setEventModel(
      url: url, eventCode: code, eventName: e.title ?? '', period: e.period,
      description: e.description ?? '', topImageUrl: e.mainImage ?? '',
      prizeInfoName: e.prizeInfoName, prizeInfoImage: e.prizeInfoImage, status: e.status);
    StampRallyEventHomePage.push(context, code);
  }

  bool joined(StampRallyEventModel e) => e.status == StampRallyEventStatus.inProgress;
  bool completed(StampRallyEventModel e) => e.status == StampRallyEventStatus.completed;

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(fetchStampRallyEventList2Provider);
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(backgroundColor: _paper, foregroundColor: _green,
        title: const Text('Meguru めぐる旅',style: TextStyle(fontWeight: FontWeight.bold))),
      drawer: Drawer(child: ListView(children: [
        const DrawerHeader(decoration: BoxDecoration(color: _green),child: Text('Meguru めぐる旅',style: TextStyle(color: Colors.white,fontSize:24))),
        ListTile(leading: const Icon(Icons.settings_outlined),title: const Text('設定'),onTap: () {
          Navigator.pop(context);
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingPage()));
        }),
        ListTile(title: const Text('プライバシーポリシー'),onTap: () => OpenAnotherUrlService.openUrl('https://jinja-net.jp/jinja-shi/%E3%83%97%E3%83%A9%E3%82%A4%E3%83%90%E3%82%B7%E3%83%BC%E3%83%9D%E3%83%AA%E3%82%B7%E3%83%BC.html')),
        ListTile(title: const Text('ライセンス情報'),onTap: () => showLicensePage(context: context)),
      ])),
      bottomNavigationBar: NavigationBar(backgroundColor: Colors.white,indicatorColor: const Color(0xFFDCEDE2),
        selectedIndex: tab,onDestinationSelected: (i) => setState(() => tab=i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),label:'ホーム'),
          NavigationDestination(icon: Icon(Icons.explore_outlined),label:'探す'),
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined),label:'スタンプ帳'),
          NavigationDestination(icon: Icon(Icons.person_outline),label:'マイページ'),
        ]),
      body: tab == 3 ? ListView(padding: const EdgeInsets.all(20),children:[
        const Text('マイページ',style: TextStyle(fontSize:24,fontWeight:FontWeight.bold,color:_green)),
        ListTile(leading: const Icon(Icons.settings_outlined),title: const Text('アカウント設定'),trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingPage()))),
      ]) : events.when(
        loading: () => const Center(child:CircularProgressIndicator()),
        error: (_,__) => Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Text('イベントを取得できませんでした'),
          TextButton(onPressed: () => ref.invalidate(fetchStampRallyEventList2Provider),child: const Text('再試行')),
        ])),
        data: (list) => RefreshIndicator(onRefresh: () async {
          ref.invalidate(travelProgressProvider);
          ref.invalidate(travelCollectionProvider);
          ref.invalidate(fetchPlaceAndStampedProvider);
          await ref.refresh(fetchStampRallyEventList2Provider.future);
        },child: ListView(key: ValueKey(tab),padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),children: [
            if(tab==0) ...home(list),
            if(tab==1) ...discover(list),
            if(tab==2) ...collection(list),
          ])),
      ),
    );
  }

  Widget heading(String text) => Padding(padding:const EdgeInsets.only(top:20,bottom:12),
    child: Text(text,style:const TextStyle(fontSize:19,fontWeight:FontWeight.bold,color:_green)));

  Widget image(StampRallyEventModel e,{double height=140}) => SizedBox(height:height,width:double.infinity,
    child: (e.mainImage ?? '').isEmpty ? const ColoredBox(color:Color(0xFFDCEDE2),child:Icon(Icons.landscape_outlined,color:_green,size:36))
      : CachedNetworkImage(imageUrl:e.mainImage!,fit:BoxFit.contain,
        errorWidget: (_,__,___) => const ColoredBox(color:Color(0xFFDCEDE2),child:Icon(Icons.landscape_outlined,color:_green))));

  List<Widget> home(List<StampRallyEventModel> list) {
    final active = list.where(joined).toList();
    final available = list.where((e)=>!joined(e)&&!completed(e)).toList();
    return [
      const Text('次の休日は、知らない街へ。',style:TextStyle(fontSize:13,color:_green)),
      const Text('旅をめぐろう',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold,color:_green)),
      const SizedBox(height:16),
      if(available.isNotEmpty) Card(clipBehavior:Clip.antiAlias,color:_green,child:InkWell(onTap:()=>openEvent(available.first),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        image(available.first,height:175),
        Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('旅のおすすめ',style:TextStyle(color:Colors.white70)),
          Text(available.first.title??'',style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),
          const Text('イベントを見る →',style:TextStyle(color:Colors.white)),
        ])),
      ]))),
      heading('参加中のラリー'),
      if(active.isEmpty) const Text('新しい旅に参加してスタンプを集めよう。'),
      ...active.map((e)=>eventCard(e,progress:true)),
      Row(children:[Expanded(child:heading('新しい旅を探す')),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('すべて見る'))]),
      if(available.isEmpty) const Text('現在、新しいイベントはありません。'),
      ...available.take(4).map((e)=>eventCard(e)),
    ];
  }

  List<Widget> discover(List<StampRallyEventModel> list) {
    final keyword=query.trim().toLowerCase();
    final filtered=list.where((e){
      final matches=[e.title,e.position,e.description].whereType<String>().any((s)=>s.toLowerCase().contains(keyword));
      return matches && (filter==0 || (filter==1&&joined(e)) || (filter==2&&completed(e)) || (filter==3&&!joined(e)&&!completed(e)));
    }).toList();
    return [
      heading('旅を探す'),
      TextField(onChanged:(s)=>setState(()=>query=s),decoration:InputDecoration(hintText:'地域・イベントを探す',prefixIcon:const Icon(Icons.search),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide.none))),
      const SizedBox(height:10),
      Wrap(spacing:8,children:List.generate(4,(i)=>ChoiceChip(label:Text(['すべて','参加中','完了済み','未参加'][i]),selected:filter==i,onSelected:(_)=>setState(()=>filter=i)))),
      if(filtered.isEmpty) const Padding(padding:EdgeInsets.all(24),child:Text('該当するイベントがありません')),
      ...filtered.map((e)=>eventCard(e,progress:joined(e))),
    ];
  }

  Widget eventCard(StampRallyEventModel e,{bool progress=false}) => Card(color:Colors.white,elevation:0,clipBehavior:Clip.antiAlias,margin:const EdgeInsets.only(bottom:12),
    child:InkWell(onTap:()=>openEvent(e),child:Padding(padding:const EdgeInsets.all(12),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      SizedBox(width:105,child:ClipRRect(borderRadius:BorderRadius.circular(10),child:image(e,height:105))),
      const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(joined(e)?'参加中':completed(e)?'完了済み':'未参加',style:const TextStyle(color:_green,fontSize:12)),
        Text(e.title??'',style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold)),
        Text(e.position??'',style:const TextStyle(color:Colors.black54,fontSize:12)),
        Text(e.period??'期間未定',style:const TextStyle(color:Colors.black54,fontSize:12)),
        PeopleCount(eventCode:e.code??''),
        if(progress&&(e.code??'').isNotEmpty) Consumer(builder:(context,ref,_)=>ref.watch(travelProgressProvider(e.code!)).when(
          data:(p)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('${p.$1} / ${p.$2} スタンプ'),
            LinearProgressIndicator(value:p.$2==0?0:p.$1/p.$2,color:_green,backgroundColor:const Color(0xFFDCEDE2)),
          ]),loading:()=>const LinearProgressIndicator(),error:(_,__)=>const Text('達成率を取得できません',style:TextStyle(fontSize:11)))),
      ])),
      const Icon(Icons.chevron_right,color:_green),
    ]))));

  List<Widget> collection(List<StampRallyEventModel> list) {
    final own=list.where((e)=>joined(e)||completed(e)).toList();
    return [
      heading('旅のスタンプ帳'),
      Card(color:Colors.white,elevation:0,child:Padding(padding:const EdgeInsets.all(16),child:Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[
        Column(children:[Text('${own.length}',style:const TextStyle(fontSize:26,color:_green,fontWeight:FontWeight.bold)),const Text('参加ラリー')]),
        Column(children:[Text('${list.where(completed).length}',style:const TextStyle(fontSize:26,color:_green,fontWeight:FontWeight.bold)),const Text('制覇ラリー')]),
      ]))),
      if(own.isEmpty) const Text('まだスタンプ帳は空です。旅に参加しましょう。'),
      ...own.map((e)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        heading(e.title??''),
        if((e.code??'').isNotEmpty) Consumer(builder:(context,ref,_)=>ref.watch(travelCollectionProvider(e.code!)).when(
          loading:()=>const LinearProgressIndicator(),error:(_,__)=>const Text('スタンプを取得できません'),
          data:(names)=>names.isEmpty?const Text('まだスタンプがありません'):Wrap(spacing:8,runSpacing:8,children:names.map((name)=>SizedBox(width:92,child:Column(children:[
            Container(width:64,height:64,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:const Color(0xFFA3483C),width:2)),child:const Icon(Icons.approval_outlined,color:Color(0xFFA3483C),size:32)),
            Text(name,textAlign:TextAlign.center,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12)),
          ]))).toList()))),
        TextButton(onPressed:()=>openEvent(e),child:const Text('ラリーを見る')),
      ])),
    ];
  }
}
