import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';

class PaginatedBlocListView<B extends BlocBase<S>, S, T> extends StatefulWidget {
  final int pageLimit;
  final int pageTriggerIndex;
  final bool isNoMoreDataShow;

  final Widget? noMoreWidget;
  final Widget? errorWidget;
  final Widget? loadingWidget;

  final bool? isResetPagination;
  final Widget Function(BuildContext context, int index, T item) itemBuilder;
  final Widget Function(BuildContext context, Widget child)? listWrapperBuilder;
  final VoidCallback onLoadMore;
  final List<T> Function(S state) items;
  final ProcessingState Function(S state) paginationFetchStatus;

  const PaginatedBlocListView({
    super.key,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.items,
    required this.paginationFetchStatus,
    this.isResetPagination,
    this.pageLimit = 10,
    this.pageTriggerIndex = 9,
    this.isNoMoreDataShow = false,
    this.noMoreWidget,
    this.errorWidget,
    this.loadingWidget,
    this.listWrapperBuilder,
  });

  @override
  State<PaginatedBlocListView<B, S, T>> createState() =>
      _PaginatedBlocListViewState<B, S, T>();
}

class _PaginatedBlocListViewState<B extends BlocBase<S>, S, T>
    extends State<PaginatedBlocListView<B, S, T>> {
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
  void didUpdateWidget(covariant PaginatedBlocListView<B, S, T> oldWidget) {
    if(widget.isResetPagination == true){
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
    if(failed) return;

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
        if(currentStatus.status == ProcessingStatus.processing){
          lastKnownItem = widget.items(state).length;
          setState(() {
            _loadingMore = true;
          });
        }
        if (currentStatus.status == ProcessingStatus.success) {
          setState(() {
            _loadingMore = false;
            isLoadTriggered = false;
          });
          print("last known item : $lastKnownItem");
          print("last widget length : ${widget.items(state).length}");
          final newItemsCount = widget.items(state).length - lastKnownItem;
          print("last subtraction : $newItemsCount");
          _getMore(newItemsCount);
          lastKnownItem = widget.items(state).length;

        } else if (currentStatus.status == ProcessingStatus.failure) {
          //TODO show or add component if failure
          if(_loadingMore){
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
          return _buildListView(items);
        },
      ),
    );
  }

  Widget _buildListView(List<T> items) {
    final bool showFooter =
        _loadingMore || failed || (!_hasMore && items.isNotEmpty);

    final itemCount = items.length + (showFooter ? 1 : 0);

    final listView = ListView.builder(
      itemCount: itemCount,
      itemBuilder: (BuildContext context, int index) {
        if (index < items.length) {
          _showItem(index);
          return widget.itemBuilder(context, index, items[index]);
        }

        if (_loadingMore) {
          return widget.loadingWidget ??
              SizedBox(
                  width : 24,
                  height : 24,
                  child : CircularProgressIndicator()
              );
        }

        if (failed) {
          if(widget.errorWidget != null){
            return widget.errorWidget;
          }
        }

        if (widget.isNoMoreDataShow && !_hasMore) {
          return widget.noMoreWidget;
        }

        return const SizedBox.shrink();
      },
    );
    return widget.listWrapperBuilder != null
        ? widget.listWrapperBuilder!(context, listView)
        : listView;
  }
}