import 'dart:convert';
import 'package:eventsapp/models/event_model.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class CreateEventScreen extends StatefulWidget {
  final EventModel? eventToEdit;
  const CreateEventScreen({super.key, this.eventToEdit});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _locationController;
  late TextEditingController _linkController;
  late TextEditingController _maxParticipantsController;

  String _mode = "offline";
  String? _base64Image;
  DateTime? _regStart, _regEnd, _eventDate;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final e = widget.eventToEdit;
    _titleController = TextEditingController(text: e?.title ?? "");
    _descController = TextEditingController(text: e?.description ?? "");
    _locationController = TextEditingController(text: e?.location ?? "");
    _linkController = TextEditingController(text: e?.meetingLink ?? "");
    _maxParticipantsController = TextEditingController(text: e?.maxParticipants.toString() ?? "");
    
    if (e != null) {
      _mode = e.mode;
      _base64Image = e.imageUrl;
      _regStart = e.registrationStart;
      _regEnd = e.registrationEnd;
      _eventDate = e.eventDate;
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }
  }

  Future<void> _selectDate(BuildContext context, Function(DateTime) onSelected) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) onSelected(pickedDate);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _base64Image == null || _regStart == null || _regEnd == null || _eventDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields and pick an image")));
      return;
    }

    setState(() => _loading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      
      EventModel eventData = EventModel(
        id: widget.eventToEdit?.id,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        imageUrl: _base64Image!,
        mode: _mode,
        location: _mode == "offline" ? _locationController.text.trim() : null,
        meetingLink: _mode == "online" ? _linkController.text.trim() : null,
        eventDate: _eventDate!,
        registrationStart: _regStart!,
        registrationEnd: _regEnd!,
        maxParticipants: int.parse(_maxParticipantsController.text),
        createdBy: widget.eventToEdit?.createdBy ?? user?.email ?? "Admin",
        createdByUid: widget.eventToEdit?.createdByUid ?? user!.uid,
        createdAt: widget.eventToEdit?.createdAt ?? DateTime.now(),
        averageRating: widget.eventToEdit?.averageRating ?? 0.0,
        totalRatings: widget.eventToEdit?.totalRatings ?? 0,
      );

      if (widget.eventToEdit != null) {
        await _firestoreService.updateEvent(eventData);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Event Updated! ✏️")));
      } else {
        await _firestoreService.createEvent(eventData);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Event Created! 🎉")));
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.eventToEdit != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Event" : "Create Event"), backgroundColor: const Color(0xff4e73df)),
      body: _loading ? const Center(child: CircularProgressIndicator()) : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Event Image", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 15),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 180, width: double.infinity,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
                  child: _base64Image == null 
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Icon(Icons.add_a_photo, size: 50, color: Colors.grey), SizedBox(height: 10), Text("Tap to select image", style: TextStyle(color: Colors.grey))],
                      ) 
                    : ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.memory(base64Decode(_base64Image!), fit: BoxFit.cover)),
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(controller: _titleController, decoration: _inputDeco("Event Title"), validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 10),
              TextFormField(controller: _descController, maxLines: 3, decoration: _inputDeco("Description"), validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _mode,
                items: ["online", "offline"].map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => _mode = v!),
                decoration: _inputDeco("Mode"),
              ),
              if (_mode == "offline") ...[const SizedBox(height: 10), TextFormField(controller: _locationController, decoration: _inputDeco("Location"), validator: (v) => _mode == "offline" && v!.isEmpty ? "Required" : null)],
              if (_mode == "online") ...[const SizedBox(height: 10), TextFormField(controller: _linkController, decoration: _inputDeco("Meeting Link"), validator: (v) => _mode == "online" && v!.isEmpty ? "Required" : null)],
              const SizedBox(height: 10),
              TextFormField(controller: _maxParticipantsController, keyboardType: TextInputType.number, decoration: _inputDeco("Max Participants"), validator: (v) => v!.isEmpty ? "Required" : null),
              const SizedBox(height: 15),
              _dateTile("Registration Starts", _regStart, (d) => setState(() => _regStart = d)),
              _dateTile("Registration Ends", _regEnd, (d) => setState(() => _regEnd = d)),
              _dateTile("Event Date", _eventDate, (d) => setState(() => _eventDate = d)),
              const SizedBox(height: 25),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff4e73df)), child: Text(isEdit ? "Update Event" : "Create Event", style: const TextStyle(color: Colors.white)))),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label) => InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)));

  Widget _dateTile(String label, DateTime? date, Function(DateTime) onSelect) {
    return ListTile(
      title: Text("$label: ${date == null ? 'Not Selected' : DateFormat('dd MMM yyyy').format(date)}"),
      trailing: const Icon(Icons.calendar_today),
      onTap: () => _selectDate(context, onSelect),
    );
  }
}
