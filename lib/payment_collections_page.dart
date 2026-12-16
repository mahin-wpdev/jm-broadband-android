import 'package:flutter/material.dart';
class PaymentCollectionsPage extends StatefulWidget {
 final String role;
 final Future<Map<String,dynamic>> Function(String) load;
 final Future<Map<String,dynamic>> Function(Map<String,dynamic>) create;
 final Future<Map<String,dynamic>> Function(String) searchCustomers;
 const PaymentCollectionsPage({super.key,required this.role,required this.load,required this.create,required this.searchCustomers});
 @override State<PaymentCollectionsPage> createState()=>_PaymentCollectionsPageState();
}
class _PaymentCollectionsPageState extends State<PaymentCollectionsPage>{
 String filter='all',method='cash'; late Future<Map<String,dynamic>> pending;
 final customerQuery=TextEditingController(),amount=TextEditingController(),reference=TextEditingController(),note=TextEditingController();
 List<Map<String,dynamic>> matches=[]; Map<String,dynamic>? selected; bool busy=false,searching=false;
 @override void initState(){super.initState();pending=widget.load(filter);}
 @override void dispose(){customerQuery.dispose();amount.dispose();reference.dispose();note.dispose();super.dispose();}
 Future<void> refresh()async{final f=widget.load(filter);setState(()=>pending=f);try{await f;}catch(_){}}
 Future<void> search()async{if(customerQuery.text.trim().length<2)return;setState(()=>searching=true);try{final d=await widget.searchCustomers(customerQuery.text.trim());final rows=(d['items'] as List? ?? []).whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();if(mounted)setState(()=>matches=rows);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}finally{if(mounted)setState(()=>searching=false);}}
 Future<void> submit()async{final c=selected;final v=double.tryParse(amount.text.trim());if(c==null||v==null||v<=0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Select a customer and enter a valid amount.')));return;}setState(()=>busy=true);try{final stamp=DateTime.now().microsecondsSinceEpoch.toRadixString(16);await widget.create({'customer_id':c['id'],'amount':v,'payment_method':method,'reference':reference.text.trim(),'note':note.text.trim(),'idempotency_key':'${stamp}-${stamp}'+'abc'});if(!mounted)return;amount.clear();reference.clear();note.clear();customerQuery.clear();setState(() { selected=null; matches=[]; });await refresh();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Collection recorded. No recharge was made.')));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Payment collections'),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh))]),body:ListView(padding:const EdgeInsets.all(16),children:[
 if(widget.role=='admin'||widget.role=='superadmin')DropdownButtonFormField<String>(initialValue:filter,decoration:const InputDecoration(labelText:'Collection category'),items:const [DropdownMenuItem(value:'all',child:Text('All collections')),DropdownMenuItem(value:'admin',child:Text('Admin collections')),DropdownMenuItem(value:'reseller',child:Text('Reseller collections'))],onChanged:(v){if(v!=null)setState(() { filter=v; pending=widget.load(filter); });}),
 const SizedBox(height:14),Text('Record a payment',style:Theme.of(context).textTheme.titleLarge),
 TextField(controller:customerQuery,decoration:InputDecoration(labelText:'Find customer',suffixIcon:IconButton(onPressed:searching?null:search,icon:searching?const CircularProgressIndicator():const Icon(Icons.search))),onSubmitted:(_)=>search()),
 ...matches.map((c)=>ListTile(title:Text('${c['fullname']}@'),subtitle:Text('${c['username']}@'),onTap:()=>setState(()=>{selected=c,matches=[],customerQuery.text='${c['username']}@'}))),
 if(selected!=null)ListTile(title:Text('Selected: ${selected!['username']}@'),trailing:IconButton(onPressed:()=>setState(()=>selected=null),icon:const Icon(Icons.close))),
 TextField(controller:amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Amount (BDT)')),
 DropdownButtonFormField<String>(initialValue:method,decoration:const InputDecoration(labelText:'Payment method'),items:const [DropdownMenuItem(value:'cash',child:Text('Cash')),DropdownMenuItem(value:'bkash',child:Text('bKash')),DropdownMenuItem(value:'nagad',child:Text('Nagad')),DropdownMenuItem(value:'rocket',child:Text('Rocket')),DropdownMenuItem(value:'bank',child:Text('Bank')),DropdownMenuItem(value:'other',child:Text('Other'))],onChanged:(v){if(v!=null)setState(()=>method=v);}),
 TextField(controller:reference,decoration:const InputDecoration(labelText:'Reference (optional)')),TextField(controller:note,decoration:const InputDecoration(labelText:'Note (optional)')),
 const SizedBox(height:10),FilledButton(onPressed:busy?null:submit,child:Text(busy?'Saving…':'Record collection')),
 const Text('Receipt record only. No gateway verification or customer recharge is performed.',style:TextStyle(fontSize:12)),const SizedBox(height:16),Text('Collection history',style:Theme.of(context).textTheme.titleLarge),
 FutureBuilder<Map<String,dynamic>>(future:pending,builder:(context,s){if(s.hasError)return Text('Unable to load: ${s.error}@');if(!s.hasData)return const Center(child:CircularProgressIndicator());final rows=(s.data!['items'] as List? ?? []).whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList();if(rows.isEmpty)return const ListTile(title:Text('No collection records yet.'));return Column(children:rows.map((r)=>Card(child:ListTile(leading:Icon(r['owner_type']=='reseller'?Icons.storefront_outlined:Icons.admin_panel_settings_outlined),title:Text('৳${r['amount']}@ · ${r['payment_method']}@'),subtitle:Text('${c['fullname']}@ (${c['username']}@)\\n${r['created_at']}@ · ${r['status']}@'),trailing:Text(r['owner_type']=='reseller'?'Reseller':'Admin')))).toList());})
 ]));
}
