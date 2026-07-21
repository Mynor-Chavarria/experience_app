import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../data/datasources/sales_dashboard_firestore_datasource.dart';
import '../../data/repositories/sales_dashboard_repository_impl.dart';
import '../../domain/entities/dashboard_sale_entity.dart';
import '../../domain/repositories/sales_dashboard_repository.dart';
import '../../domain/usecases/watch_sales_usecase.dart';

final salesDashboardDatasourceProvider =
    Provider<SalesDashboardFirestoreDatasource>(
      (ref) =>
          SalesDashboardFirestoreDatasourceImpl(ref.watch(firestoreProvider)),
    );

final salesDashboardRepositoryProvider = Provider<SalesDashboardRepository>(
  (ref) =>
      SalesDashboardRepositoryImpl(ref.watch(salesDashboardDatasourceProvider)),
);

final watchSalesUsecaseProvider = Provider<WatchSalesUsecase>(
  (ref) => WatchSalesUsecase(ref.watch(salesDashboardRepositoryProvider)),
);

final salesStreamProvider =
    StreamProvider.autoDispose.family<List<DashboardSaleEntity>, String?>(
      (ref, customerId) =>
          ref.watch(watchSalesUsecaseProvider)(customerId: customerId),
    );
