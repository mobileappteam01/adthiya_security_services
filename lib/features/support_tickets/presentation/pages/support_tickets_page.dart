import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_bloc.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_state.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/widgets/support_ticket_list_tile.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/empty_view.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Lists the authenticated agent's support tickets.
class SupportTicketsPage extends StatefulWidget {
  const SupportTicketsPage({
    required this.onTicketSelected,
    required this.onCreateTicket,
    super.key,
    this.listBloc,
  });

  final ValueChanged<int> onTicketSelected;
  final VoidCallback onCreateTicket;
  final SupportTicketsListBloc? listBloc;

  @override
  State<SupportTicketsPage> createState() => _SupportTicketsPageState();
}

class _SupportTicketsPageState extends State<SupportTicketsPage> {
  late final SupportTicketsListBloc _bloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.listBloc == null;
    _bloc = widget.listBloc ?? getIt<SupportTicketsListBloc>();
    _bloc.add(const SupportTicketsListRequested());
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = AppResponsive.pagePaddingOf(context);

    return BlocProvider.value(
      value: _bloc,
      child: AppScaffold(
        title: 'My Support Tickets',
        actions: [
          IconButton(
            tooltip: 'Create ticket',
            onPressed: widget.onCreateTicket,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
        body: SafeArea(
          child: BlocBuilder<SupportTicketsListBloc, SupportTicketsListState>(
            builder: (context, state) {
              return switch (state) {
                SupportTicketsListInitial() ||
                SupportTicketsListLoading() =>
                  const Center(
                    child: AppLoader(message: 'Loading tickets...'),
                  ),
                SupportTicketsListFailure(:final message) => ErrorView(
                    message: message,
                    onRetry: () => _bloc.add(
                      const SupportTicketsListRequested(),
                    ),
                  ),
                SupportTicketsListLoaded(:final tickets, :final isRefreshing) =>
                  tickets.isEmpty
                      ? EmptyView(
                          message: 'No support tickets yet.',
                          actionLabel: 'Create Ticket',
                          onAction: widget.onCreateTicket,
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            _bloc.add(const SupportTicketsListRefreshed());
                            await _bloc.stream.firstWhere(
                              (next) =>
                                  next is SupportTicketsListLoaded &&
                                  !next.isRefreshing,
                            );
                          },
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              pad,
                              AppSpacing.md,
                              pad,
                              AppSpacing.xxl,
                            ),
                            itemCount: tickets.length + (isRefreshing ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              if (isRefreshing && index == 0) {
                                return const Padding(
                                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: LinearProgressIndicator(minHeight: 2),
                                );
                              }
                              final ticketIndex =
                                  isRefreshing ? index - 1 : index;
                              final ticket = tickets[ticketIndex];
                              return SupportTicketListTile(
                                ticket: ticket,
                                onTap: () =>
                                    widget.onTicketSelected(ticket.id),
                              );
                            },
                          ),
                        ),
              };
            },
          ),
        ),
      ),
    );
  }
}
