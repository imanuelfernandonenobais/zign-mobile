import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:grouped_list/grouped_list.dart';

class GroupedPaginatedBlocListView<B extends BlocBase<S>, S, T>
    extends StatefulWidget {
  final int pageLimit;
  final int pageTriggerIndex;
  final bool isNoMoreDataShow;

  final Widget? noMoreWidget;
  final Widget? errorWidget;
  final Widget? loadingWidget;

  final bool? isResetPagination;

  final Widget Function(BuildContext context, int index, T item) itemBuilder;
  final Widget Function(BuildContext context, Widget child)? listWrapperBuilder;
  final int Function(T a, T b)? itemComparator;

  /// Dipanggil saat perlu load page berikutnya
  final VoidCallback onLoadMore;

  /// Mengambil semua item dari state Bloc
  final List<T> Function(S state) items;

  /// Status proses pagination (processing, success, failure)
  final ProcessingState Function(S state) paginationFetchStatus;

  /// Fungsi untuk menentukan grup dari tiap item
  final dynamic Function(T item) groupBy;

  /// Widget separator antar grup
  final Widget Function(dynamic group)? groupSeparatorBuilder;

  final GroupedListOrder groupedListOrder;

  const GroupedPaginatedBlocListView({
    super.key,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.items,
    required this.paginationFetchStatus,
    required this.groupBy,
    this.groupSeparatorBuilder,
    this.isResetPagination,
    this.pageLimit = 10,
    this.pageTriggerIndex = 9,
    this.isNoMoreDataShow = false,
    this.noMoreWidget,
    this.errorWidget,
    this.loadingWidget,
    this.listWrapperBuilder,
    this.itemComparator,
    this.groupedListOrder = GroupedListOrder.ASC
  });

  @override
  State<GroupedPaginatedBlocListView<B, S, T>> createState() =>
      _GroupedPaginatedBlocListViewState<B, S, T>();
}

class _GroupedPaginatedBlocListViewState<B extends BlocBase<S>, S, T>
    extends State<GroupedPaginatedBlocListView<B, S, T>> {
  bool _loadingMore = false;
  bool _hasMore = true;
  int lastKnownItem = 0;
  bool failed = false;
  bool isLoadTriggered = false;

  @override
  void initState() {
    super.initState();
    if (widget.pageTriggerIndex >= widget.pageLimit) {
      throw ArgumentError('pageTriggerIndex must be less than pageLimit.');
    }
  }

  @override
  void didUpdateWidget(covariant GroupedPaginatedBlocListView<B, S, T> oldWidget) {
    if (widget.isResetPagination == true) {
      resetPage();
    }
    super.didUpdateWidget(oldWidget);
  }

  void resetPage() {
    if (!mounted) return;
    setState(() {
      _loadingMore = false;
      _hasMore = true;
      lastKnownItem = 0;
      failed = false;
    });
  }

  void _getMore(int newItemsCount) {
    if (!mounted) return;
    setState(() {
      _loadingMore = false;
      if (newItemsCount < widget.pageLimit) {
        _hasMore = false;
      }
    });
  }

  void _showItem(int index) {
    final totalItems = widget.items(context.read<B>().state).length;
    final nextTriggerIndex = totalItems - (widget.pageLimit - widget.pageTriggerIndex);
    if (failed) return;

    print("Paginate Index : $index Next trigger : $nextTriggerIndex Total items : $totalItems Page limit : ${widget.pageLimit}");
    if (index == nextTriggerIndex && !isLoadTriggered && _hasMore && totalItems >= widget.pageLimit) {
      isLoadTriggered = true;
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<B, S>(
      listenWhen: (prev, curr) {
        final prevStatus = widget.paginationFetchStatus(prev);
        final currStatus = widget.paginationFetchStatus(curr);
        return prevStatus.status != currStatus.status || !failed;
      },
      listener: (context, state) {
        final currentStatus = widget.paginationFetchStatus(state);

        if (currentStatus.status == ProcessingStatus.processing) {
          lastKnownItem = widget.items(state).length;
          setState(() => _loadingMore = true);
        }

        if (currentStatus.status == ProcessingStatus.success) {
          setState(() {
            _loadingMore = false;
            isLoadTriggered = false;
          });
          final newItemsCount = widget.items(state).length - lastKnownItem;
          _getMore(newItemsCount);
          lastKnownItem = widget.items(state).length;

        } else if (currentStatus.status == ProcessingStatus.failure) {
          if (_loadingMore) {
            setState(() {
              failed = true;
              _loadingMore = false;
              isLoadTriggered = false;
            });
          }
        }
      },
      child: BlocBuilder<B, S>(
        builder: (context, state) {
          final items = widget.items(state);
          return _buildGroupedList(items);
        },
      ),
    );
  }

  Widget _buildGroupedList(List<T> items) {
    final listView = GroupedListView<T, dynamic>(
      elements: items,
      groupBy: widget.groupBy,
      groupSeparatorBuilder: widget.groupSeparatorBuilder ??
              (group) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              group.toString(),
              style : AppFont.getFont(scale: AppFontTypeScale.titleSmall)
            )
          ),
      itemBuilder: (context, element) {
        final index = items.indexOf(element);
        _showItem(index);
        return widget.itemBuilder(context, index, element);
      },
      itemComparator: widget.itemComparator,
      order: widget.groupedListOrder,
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
    );

    final wrappedList = widget.listWrapperBuilder != null
        ? widget.listWrapperBuilder!(context, listView)
        : listView;

    return Column(
      children: [
        Expanded(child: wrappedList),
        if (_loadingMore)
          widget.loadingWidget ??
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
        if (failed && widget.errorWidget != null) widget.errorWidget!,
        if (widget.isNoMoreDataShow && !_hasMore)
          widget.noMoreWidget ?? const SizedBox.shrink(),
      ],
    );
  }
}
