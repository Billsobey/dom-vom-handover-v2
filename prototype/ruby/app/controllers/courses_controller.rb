class CoursesController < ApplicationController
  before_action :set_course, only: [:show]

  def index
    # List all available courses
    @courses = Course.where(open: true).order(:name)
    
    respond_to do |format|
      format.html
      format.json { render json: format_courses_json(@courses) }
    end
  end

  def show
    # Show course details
    respond_to do |format|
      format.html
      format.json { render json: format_course_json(@course) }
    end
  end

  private

  def set_course
    @course = Course.find_by!(code: params[:id].upcase)
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html do
        flash[:alert] = 'Course not found'
        redirect_to courses_path
      end
      format.json { render json: { error: 'Course not found' }, status: :not_found }
    end
  end

  def format_courses_json(courses)
    courses.map { |c| format_course_json(c) }
  end

  def format_course_json(course)
    {
      code: course.code,
      name: course.name,
      tariff_points: course.tariff_points,
      open: course.open,
      is_foundation: course.is_foundation,
      gcse_requirements: course.gcse_requirements,
      script_type: course.script_type,
      route_type: course.route_type,
      academic_call_required: course.academic_call_required,
      cross_sell_options: course.cross_sell_options,
      deferrals_accepted: course.deferrals_accepted,
      verbal_offer_allowed: course.verbal_offer_allowed
    }
  end
end
