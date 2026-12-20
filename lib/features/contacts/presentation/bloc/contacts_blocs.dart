import '../../../intel/presentation/bloc/list/intel_list_bloc.dart';
import '../../domain/entities/contacts_directory.dart';

export '../../../intel/presentation/bloc/list/intel_list_bloc.dart';

// Siyahı üçün "Kəşfiyyat"ın bloc-u istifadə olunur.
typedef ContactsBloc = IntelListBloc<ContactRow, ContactsFilter>;
typedef ContactsState = IntelListState<ContactRow, ContactsFilter>;
