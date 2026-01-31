import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rawafid/constants/app_theme.dart';
import 'package:rawafid/widgets/app_footer.dart';
import 'package:rawafid/widgets/modern_bottom_nav.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart' as intl;
import '../providers/app_provider.dart';
import '../widgets/drawer_widget.dart';

class CourseApplicationForm extends StatefulWidget {
  @override
  State<CourseApplicationForm> createState() => _CourseApplicationFormState();
}

class _CourseApplicationFormState extends State<CourseApplicationForm> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  TextEditingController name=TextEditingController();
  TextEditingController phone=TextEditingController();
  DateTime? selectedDate; // For storing selected date
  TextEditingController dateController = TextEditingController();
  TextEditingController college=TextEditingController();
  TextEditingController speciality=TextEditingController();
  TextEditingController email=TextEditingController();
  String courseType="نوع الدورة التدريبية";
  String study='التحصيل الدراسي';

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2040),
    );
    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
        dateController.text = intl.DateFormat('yyyy-MM-dd')
            .format(selectedDate!); // Format the date as needed
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Image.asset("assets/images/rwafid.png",color: AppTheme.primaryGold,),
          ),
          title: Text(
            "استمارة الدورات",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16.sp),
          ),
          actions:[
            Padding(
              padding: const EdgeInsets.only(right: 18.0),
              child: Builder(
                  builder: (BuildContext context) {
                    return IconButton(
                      icon: Image.asset("assets/images/menu.png",color: AppTheme.primaryGold,),
                      onPressed: () {
                        Scaffold.of(context).openEndDrawer();
                      },
                    );
                  }
              ),
            ),
          ]
      ),
      endDrawer:  DrawerWidget(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with gradient background
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryNavy,
                    AppTheme.secondaryNavy,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "بإمكانك التقديم على الدورات من خلال الاستمارة",
                style: TextStyle(color: Colors.white, fontSize: 15.sp),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16),

            // Form Fields
            Expanded(
              child: SingleChildScrollView(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField("الاسم الثلاثي",name,TextInputType.text,(value){
                         if(value!.isEmpty||value.length<5){
                           return "الاسم قصير جدا";
                         }
                         return null;
                        }),
                        _buildTextField("رقم الهاتف",phone,TextInputType.phone,(value){
                          if (value == null || value.trim().isEmpty) {
                            return "رجاءا قم بادخال رقم الهاتف"; // Allow empty input
                          }
                          String localNumber = value;
                          RegExp iraqPhoneNumberRegex = RegExp(r'^(?:\+964|0)?7[0-9]{9}$');
                    
                          if (!iraqPhoneNumberRegex.hasMatch(localNumber.trim())) {
                            return 'الرجاء إدخال رقم هاتف صالح'; // "Please enter a valid Iraqi phone number"
                          }
                          else{
                            return null;
                          }
                        },),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: TextFormField(
                            controller: dateController,
                            readOnly: true, // Prevent manual input
                            onTap: () => _selectDate(
                                context),
                            decoration: InputDecoration(
                              suffixIcon: const Icon(
                                  Icons.calendar_today,
                                  color: Colors.grey),
                              hintText: "تاريخ الميلاد",
                              hintStyle: TextStyle(
                                fontSize: 14.sp
                              ),
                              filled: true,
                              fillColor: AppTheme.secondaryNavy,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color:  AppTheme.primaryNavy),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color:  AppTheme.primaryNavy),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color:  AppTheme.primaryNavy, width: 2),
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                        _buildStudyTypeField(),
                        _buildTextField("الكلية",college,TextInputType.text,(value){
                          if(value!.isEmpty){
                            return "هذا الحقل مطلوب";
                          }
                          return null;
                        }),
                        _buildTextField("التخصص",speciality,TextInputType.text,(value){
                          if(value!.isEmpty){
                            return "هذا الحقل مطلوب";
                          }
                          return null;
                        }),
                        _buildTextField("الايميل",email,TextInputType.emailAddress,(value){
                          // Regular expression for validating an email
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

                          if (value == null || value.isEmpty) {
                            return "رجاءًا أدخل البريد الإلكتروني"; // Arabic string for empty email
                          } else if (!emailRegex.hasMatch(value)) {
                            return "البريد الإلكتروني غير صالح"; // Arabic string for invalid email
                          }

                          return null; // Valid email
                        }),
                        _buildCourseTypeField(),
                          // Buttons
            SizedBox(
               width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Cancel action
                  Provider.of<AppProvider>(context, listen: false)
                      .changeScreenIndex(0);
                },
                style: ElevatedButton.styleFrom(
                                    backgroundColor:  AppTheme.primaryNavy,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)
                  )
                ),
                child: Text(
                  "الغاء",
                ),
              ),
            ),
            SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Submit action
                  var validate=_formKey.currentState!.validate();
                  if(selectedDate==null){
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("رجاءا قم باختيار تاريخ ميلادك "),
                          backgroundColor: Colors.red,)
                    );
                  }
                 else if(study=='التحصيل الدراسي'){
                    ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(content: Text("رجاءا قم باختيار تحصيلك الدراسي "),
                      backgroundColor: Colors.red,)
                    );
                  }else if(courseType=="نوع الدورة التدريبية"){
                    ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text("رجاءا قم باختيار نوع الدورة "),
                        backgroundColor: Colors.red,)
                    );
                  }else if(validate){
                   Provider.of<AppProvider>(context,listen: false).createCourse(
                       courseName: courseType,
                       phoneNumber: phone.text.trim(),
                       email: email.text.trim(),
                       study: study,
                       date: selectedDate.toString(),
                       speciality: speciality.text.trim(),
                       collage: college.text.trim(),
                       fullName: name.text.trim()).then((message){
                         if(message=="true"){
                           ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text("تم ارسال الاستمارة بنجاح"),
                                 backgroundColor: Colors.green,)
                           );
                           Provider.of<AppProvider>(context, listen: false)
                               .changeScreenIndex(0);
                         }else{
                           ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message),
                                 backgroundColor: Colors.red,)
                           );
                         }
                   });
                  }else{
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("رجاءا قم بملئ الحقول المطلوبة "))
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                side:BorderSide(color:  AppTheme.primaryNavy),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)
                    )
                ),
                child: Text(
                  "ارسال",
                  style: TextStyle(color:  AppTheme.primaryNavy),
                ),
              ),
            ),
            AppFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),


            SizedBox(height: 10),
            // Footer
            
          ],
        ),
      ),
   bottomNavigationBar: ModernBottomNav(),
    );
  }

 

  // Helper method to build a text field
  Widget _buildTextField(String hintText,TextEditingController _controller,TextInputType type,FormFieldValidator<String> validator) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: type,
        controller: _controller,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey.shade400
          ),
          filled: true,
          fillColor: AppTheme.secondaryNavy,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  // Helper method to build a dropdown field
  Widget _buildCourseTypeField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: AppTheme.secondaryNavy,
          hintText: courseType,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            hint: Text(courseType,style: TextStyle(
              fontSize: 14.sp
            ),),
            items: <String>['دورة اللغة الانكليزية', 'دورة صناعة المحتوى', 'دورة التصوير' ,'التدريب على المحاماة',"دورة الحرب الناعمة","دورة تقديم البرامج وفن الالقاء","دورة تعليم الحاسوب","دورة المونتاج",]
                .map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value,style: TextStyle(
                  fontSize: 13.sp
                ),),
              );
            }).toList(),
            onChanged: (newValue) {
              // Handle dropdown selection
              setState(() {
                courseType=newValue!;
              });
            },
          ),
        ),
      ),
    );
  }
  // Helper method to build a dropdown field
  Widget _buildStudyTypeField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: AppTheme.secondaryNavy,
          hintText: study,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppTheme.secondaryNavy),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            hint: Text(study,style: TextStyle(
              fontSize: 14.sp
            ),),
            items: <String>['ابتدائية', 'متوسطة', 'اعدادية' ,'دبلوم',"دبلوم عالي","بكالوريوس","ماجستير","دكتوراه"]
                .map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value,style: TextStyle(
                    fontSize: 13.sp
                ),),
              );
            }).toList(),
            onChanged: (newValue) {
              // Handle dropdown selection
              setState(() {
                study=newValue!;
              });
            },
          ),
        ),
      ),
    );
  }
}
