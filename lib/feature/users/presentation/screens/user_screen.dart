import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../domain/entities/user_entity.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';
import '../../service_locator.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserBloc(sl())..add(GetUsersEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text("Users with BLoC"), centerTitle: true),
        body: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UserLoading) {
              return ListView.builder(
                itemCount: 8,
                itemBuilder: (context, index) {
                  return const Skeletonizer(
                    enabled: true,
                    child: ListTile(
                      leading: CircleAvatar(),
                      title: Text("Loading name"),
                      subtitle: Text("Loading email"),
                    ),
                  );
                },
              );
            } else if (state is UserLoaded) {
              return ListView.separated(
                itemCount: state.users.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (context, index) {
                  UserEntity user = state.users[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(user.name[0])),
                      title: Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.email),
                          Text(user.phone),
                          Text("${user.address.city}, ${user.address.street}"),
                          Text("Company: ${user.company.name}"),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(user.name),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Email: ${user.email}"),
                                Text("Phone: ${user.phone}"),
                                Text("Website: ${user.website}"),
                                Text("Company: ${user.company.name}"),
                                Text(
                                  "Address: ${user.address.street}, ${user.address.city}",
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            } else if (state is UserError) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return const Center(child: Text("Press button to load users"));
          },
        ),
      ),
    );
  }
}
