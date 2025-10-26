class UserMailer < ApplicationMailer
  default from: 'no-reply@yourapp.com'
  
  def movie_import_notification(user, movie_import, message)
    @user = user
    @movie_import = movie_import
    @message = message
    
    mail(to: @user.email, subject: "Importação de Filmes - #{@movie_import.status}")
  end
end