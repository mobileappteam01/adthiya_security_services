import 'package:adithya_security_services/features/companies/domain/entities/company_directory_item.dart';
import 'package:equatable/equatable.dart';

sealed class CompanyListEvent extends Equatable {
  const CompanyListEvent();

  @override
  List<Object?> get props => const [];
}

final class CompanyListRequested extends CompanyListEvent {
  const CompanyListRequested();
}

final class CompanyListRefreshed extends CompanyListEvent {
  const CompanyListRefreshed();
}

sealed class CompanyListState extends Equatable {
  const CompanyListState();

  @override
  List<Object?> get props => const [];
}

final class CompanyListInitial extends CompanyListState {
  const CompanyListInitial();
}

final class CompanyListLoading extends CompanyListState {
  const CompanyListLoading();
}

final class CompanyListEmpty extends CompanyListState {
  const CompanyListEmpty();
}

final class CompanyListFailure extends CompanyListState {
  const CompanyListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CompanyListLoaded extends CompanyListState {
  const CompanyListLoaded(this.companies, {this.isRefreshing = false});

  final List<CompanyDirectoryItem> companies;
  final bool isRefreshing;

  CompanyListLoaded copyWith({
    List<CompanyDirectoryItem>? companies,
    bool? isRefreshing,
  }) {
    return CompanyListLoaded(
      companies ?? this.companies,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [companies, isRefreshing];
}
