import 'package:flutter/material.dart';
class MessageLogsPage extends StatefulWidget {
 final String role;
 final Future<Map<String,dynamic>> Function(String) load;
 const MessageLogsPage({super.key,required this.role,required this.load});
 @override State<MessageLogsPage> createState()=>_MessageLogsPageState();
}
class _MessageLogsPageState extends State<MessageLogsPage>{
 String filter='all';late Future<Map<String,dynamic>> pending;
 @override void initState(){super.initState();pending=widget.load(filter);}
 Future<void> refresh()async{final f=widget.load(filter);setState(()=>pending=f);try{await f;}catch(_){}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('SMS logs'),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh))]),body:Column(children:[
 if(widget.role=='admin'||widget.role=='superadmin')Padding(padding:const EdgeInsets.all(12),child:DropdownButtonFormField<String>(initialValue:filter,decoration:const InputDecoration(labelText:'SMS category'),items:const [DropdownMenuItem(value:'all',child:Text('All SMS')),DropdownMenuItem(value:'admin',child:Text('Admin SMS')),DropdownMenuItem(value:'reseller',child:Text('Reseller SMS'))],onChanged:(v){if(v!=null)setState(() { filter=v; pending=widget.load(filter); });})),
 Expanded(child:FutureBuilder<Map<String,dynamic>>(future:pending,builder:(context,s){if(s.hasError)return Center(child:Text('Unable to load SMS logs: ${s.error}'));if(!s.hasData)return const Center(child:CircularProgressIndicator());final rows=(s.data!['items'] as List? ?? []).whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();if(rows.isEmpty)return const Center(child:Text('No SMS records'));return RefreshIndicator(onRefresh:refresh,child:ListView.builder(itemCount:rows.length,itemBuilder:(context,i){final r=rows[i];return Card(child:ListTile(leading:const Icon(Icons.sms_outlined),title:Text('${r['recipient']}'),subtitle:Text('${r['message_type']} · ${r['sent_at']}\\n${r['message_content'] ?? ''}\\n${r['source_type']=='reseller'?'Reseller #${r['reseller_id']}':'Admin'}'),isThreeLine:true,trailing:Text('${r['status']}')));}));}))
 ]));
}
