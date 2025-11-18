import 'package:flutter/material.dart';

void main() {
  runApp(const SmartHomeApp());
}

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[200],
      ),
      debugShowCheckedModeBanner: false,
      home: const DashboardScreen(),
    );
  }
}

class Device {
  String name;
  String room;
  String type;
  bool isOn;
  double level;

  Device({
    required this.name,
    required this.room,
    required this.type,
    this.isOn = false,
    this.level = 50,
  });

  IconData get icon {
    switch (type) {
      case "Light":
        return Icons.lightbulb_outline;
      case "Fan":
        return Icons.toys;
      case "AC":
        return Icons.ac_unit;
      case "Camera":
        return Icons.videocam;
      default:
        return Icons.device_unknown;
    }
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Device> devices = [
    Device(name: "Living Room Light", type: "Light", room: "Living Room", isOn: true, level: 80),
    Device(name: "Bedroom Fan", type: "Fan", room: "Bedroom", isOn: false, level: 40),
    Device(name: "Hall AC", type: "AC", room: "Hall", isOn: false, level: 70),
    Device(name: "Front Door Cam", type: "Camera", room: "Entrance", isOn: true),
  ];

  void addDevice(Device d) {
    setState(() {
      devices.add(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Home Dashboard"),
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: CircleAvatar(
              backgroundImage: NetworkImage("https://i.pravatar.cc/100"),
            ),
          )
        ],
      ),

      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: mq.width > 600 ? 3 : 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemCount: devices.length,
        itemBuilder: (context, index) {
          final d = devices[index];
          return InkWell(
            onTap: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeviceDetails(device: d),
                ),
              );

              if (updated != null) {
                setState(() {});
              }
            },
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(d.icon, size: 30, color: Colors.indigo),
                        const Spacer(),
                        Switch(
                          value: d.isOn,
                          onChanged: (v) {
                            setState(() {
                              d.isOn = v;
                            });
                          },
                        )
                      ],
                    ),

                    const SizedBox(height: 10),
                    Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text("${d.room} • ${d.type}", style: const TextStyle(color: Colors.black54)),

                    const Spacer(),
                    Text(d.isOn ? "${d.type} is ON" : "${d.type} is OFF"),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AddDeviceDialog(onAdd: addDevice),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class DeviceDetails extends StatefulWidget {
  final Device device;

  const DeviceDetails({Key? key, required this.device}) : super(key: key);

  @override
  State<DeviceDetails> createState() => _DeviceDetailsState();
}

class _DeviceDetailsState extends State<DeviceDetails> {
  late Device d;

  @override
  void initState() {
    super.initState();
    d = widget.device;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(d.name),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(d.icon, size: 140, color: Colors.indigo),

            const SizedBox(height: 20),
            Text("Room: ${d.room}"),
            Text("Status: ${d.isOn ? 'ON' : 'OFF'}", style: const TextStyle(fontSize: 18)),

            Switch(
              value: d.isOn,
              onChanged: (v) => setState(() => d.isOn = v),
            ),

            const SizedBox(height: 20),
            if (d.type != "Camera")
              Column(
                children: [
                  Slider(
                    value: d.level,
                    min: 0,
                    max: 100,
                    onChanged: (v) => setState(() => d.level = v),
                  ),
                  Text("${d.level.round()}%"),
                ],
              ),

            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, d);
              },
              child: const Text("Save"),
            )
          ],
        ),
      ),
    );
  }
}

class AddDeviceDialog extends StatefulWidget {
  final Function(Device) onAdd;

  const AddDeviceDialog({Key? key, required this.onAdd}) : super(key: key);

  @override
  State<AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  final name = TextEditingController();
  final room = TextEditingController();
  String type = "Light";
  bool status = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Device"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: "Device Name")),
          TextField(controller: room, decoration: const InputDecoration(labelText: "Room")),

          DropdownButton<String>(
            value: type,
            items: ["Light", "Fan", "AC", "Camera"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => type = v!),
          ),

          Row(
            children: [
              const Text("Status"),
              const Spacer(),
              Switch(value: status, onChanged: (v) => setState(() => status = v)),
            ],
          ),
        ],
      ),

      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () {
            widget.onAdd(Device(
              name: name.text,
              room: room.text,
              type: type,
              isOn: status,
            ));
            Navigator.pop(context);
          },
          child: const Text("Add"),
        )
      ],
    );
  }
}
